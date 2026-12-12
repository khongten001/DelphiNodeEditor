unit FMX.NodeEditor.Parser.JSONDocument;

interface

uses
  System.Classes, System.SysUtils, System.SyncObjs, System.Types, FMX.Controls, FMX.Dialogs,
  System.JSON, FMX.NodeEditor, FMX.NodeEditor.Node, System.Generics.Collections,
  FMX.NodeEditor.Types, FMX.NodeEditor.Parser, FMX.NodeEditor.Graph;

{$SCOPEDENUMS ON}

type
  TJsonImportFinishedEvent = procedure(Sender: TObject; Success: Boolean;
    const ErrorMessage: string) of object;

  TJsonNodeEditor = class(TGraphParser)
  private
    FNodeEditor: TNodeEditor;
    FLoading: Boolean;
    FImportThread: TThread;
    FProgressLock: TCriticalSection;
    FOnImportFinished: TJsonImportFinishedEvent;
    procedure StartImport(const Value, FileName: string);
    procedure FinishImport(AThread: TThread);
  protected
    procedure SetProgress(Value: Single; const Msg: string = ''); override;
  public
    procedure Clear; override;
    procedure LoadFromString(const Value: string); override;
    procedure LoadFromStringAsync(const Value: string);
    procedure LoadFromFileAsync(const FileName: string);
    procedure CancelImport;
    // Cancels queued publication too; no completion callback is delivered.
    procedure CancelImportAndWait;
    function GetProgress: Single; override;
    function GetProgressMsg: string; override;
    function SaveToString(const Formatted: Boolean = True): string; override;
    constructor Create(AEditor: TNodeEditor); override;
    destructor Destroy; override;
    property IsLoading: Boolean read FLoading;
    property OnImportFinished: TJsonImportFinishedEvent read FOnImportFinished write FOnImportFinished;
  end;

implementation

uses
  System.IOUtils, System.Math, FMX.NodeEditor.Node.JSON, FMX.NodeEditor.Executor.Runtime;

type
  EJsonImportCancelled = class(EAbort);
  TJsonBuildProgress = procedure(Value: Single; const Msg: string) of object;

  TJsonBuildItem = record
    Parent: TCustomNode;
    Data: TJSONValue;
    Name: string;
    Depth, Index: Integer;
    ParentIsArray: Boolean;
  end;

  TJsonGraphBuilder = class
  private
    FWorker: TThread;
    FProgress: TJsonBuildProgress;
    procedure CheckCancelled;
    function CreateNode(const Item: TJsonBuildItem; Row: Integer): TCustomNode;
    function CountNodes(Data: TJSONValue): Int64;
  public
    constructor Create(AWorker: TThread; AProgress: TJsonBuildProgress);
    function Build(const Value: string): TNodeGraph;
  end;

  IJsonImportDelivery = interface
    ['{F7E4A2A4-2440-467E-AE51-1D5F0D615174}']
    procedure Deliver;
    procedure Cancel;
  end;

  // The UI queue can retain an already-dequeued callback after cancellation.
  // Keep its lifetime independent of the worker and invalidate targets on the UI thread.
  TJsonImportDelivery = class(TInterfacedObject, IJsonImportDelivery)
  private
    FOwner: TJsonNodeEditor;
    FWorker: TThread;
  public
    constructor Create(AOwner: TJsonNodeEditor; AWorker: TThread);
    procedure Deliver;
    procedure Cancel;
  end;

  TJsonImportThread = class(TThread)
  private
    FOwner: TJsonNodeEditor;
    FValue, FFileName, FErrorMessage: string;
    FResult: TNodeGraph;
    FDelivery: IJsonImportDelivery;
    function ReadInput: string;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TJsonNodeEditor; const Value, FileName: string);
    destructor Destroy; override;
    function Cancelled: Boolean;
  end;

function JSONTypeName(AValue: TJSONValue): string;
begin
  if AValue is TJSONObject then
    Result := 'object'
  else if AValue is TJSONArray then
    Result := 'array'
  else if AValue is TJSONString then
    Result := 'string'
  else if AValue is TJSONNumber then
    Result := 'number'
  else if AValue is TJSONBool then
    Result := 'boolean'
  else
    Result := 'null';
end;

{ TJsonNodeEditor }

constructor TJsonNodeEditor.Create(AEditor: TNodeEditor);
begin
  inherited Create(AEditor);
  FProgressLock := TCriticalSection.Create;
  FNodeEditor := AEditor;
  RegisterJSONValueNodes(FNodeEditor.Graph.Registry);
end;

procedure TJsonNodeEditor.Clear;
begin
  CancelImportAndWait;
  FNodeEditor.Clear;
end;

{ TJsonGraphBuilder }

constructor TJsonGraphBuilder.Create(AWorker: TThread; AProgress: TJsonBuildProgress);
begin
  inherited Create;
  FWorker := AWorker;
  FProgress := AProgress;
end;

procedure TJsonGraphBuilder.CheckCancelled;
begin
  if (FWorker <> nil) and TThread.CheckTerminated then
    raise EJsonImportCancelled.Create('JSON import cancelled');
end;

function TJsonGraphBuilder.CountNodes(Data: TJSONValue): Int64;
begin
  Result := 0;
  var Pending := TStack<TJSONValue>.Create;
  try
    Pending.Push(Data);
    while Pending.Count > 0 do
    begin
      CheckCancelled;
      var Item := Pending.Pop;
      Inc(Result);
      if Item is TJSONObject then
        for var Pair in TJSONObject(Item) do
        begin
          CheckCancelled;
          Pending.Push(Pair.JsonValue);
        end
      else if Item is TJSONArray then
        for var Child in TJSONArray(Item) do
        begin
          CheckCancelled;
          Pending.Push(Child);
        end;
    end;
  finally
    Pending.Free;
  end;
end;

function TJsonGraphBuilder.CreateNode(const Item: TJsonBuildItem; Row: Integer): TCustomNode;
begin
  CheckCancelled;
  // Detached runtime nodes: never access the live editor or registry on the worker.
  if Item.Parent = nil then
    Result := TJSONValueNode.Create
  else if Item.Data is TJSONNull then
    Result := TJSONNullValueNode.Create
  else if Item.Data is TJSONObject then
    Result := TJSONObjectValueNode.Create
  else if Item.Data is TJSONArray then
    Result := TJSONArrayValueNode.Create
  else if Item.Data is TJSONString then
    Result := TJSONStringValueNode.Create
  else if Item.Data is TJSONNumber then
    Result := TJSONNumberValueNode.Create
  else
    Result := TJSONBooleanValueNode.Create;
  try
    Result.SetupPins;
    Result.Title := Item.Name + ': ' + JSONTypeName(Item.Data);
    if Result is TJSONValueNode then
    begin
      Result.FindValue('JSON').JSONValue := Item.Data.ToJSON;
      if Item.Data is TJSONObject then
        Result.HeaderColor := $FF8C5700
      else if Item.Data is TJSONArray then
        Result.HeaderColor := $FF830D0D
      else if Item.Data is TJSONString then
        Result.HeaderColor := $FF0046AE
      else if Item.Data is TJSONNumber then
        Result.HeaderColor := $FF9D0068
      else if Item.Data is TJSONBool then
        Result.HeaderColor := $FFA63C00
      else
        Result.HeaderColor := $FF4F4F4F;
    end
    else if Item.ParentIsArray then
      Result.FindValue('XPath').StringValue := '/[' + (Item.Index + 1).ToString + ']'
    else
    begin
      // A quoted member selector also handles empty names and XPath punctuation.
      var Name := TJSONString.Create(Item.Name);
      try
        Result.FindValue('XPath').StringValue := '/[' + Name.ToJSON + ']';
      finally
        Name.Free;
      end;
    end;
    if Item.Parent = nil then
    begin
      Result.X := 40;
      Result.Y := 60;
    end
    else
    begin
      Result.X := 80 + Item.Depth * 350;
      Result.Y := 60 + Row * 140;
    end;
    Result.Height := 0;
  except
    Result.Free;
    raise;
  end;
end;

function TJsonGraphBuilder.Build(const Value: string): TNodeGraph;
begin
  CheckCancelled;
  FProgress(0.05, 'JSON parsing');
  var Data := TJSONValue.ParseJSONValue(Value);
  if Data = nil then
    raise EConvertError.Create('Invalid JSON');
  try
    CheckCancelled;
    var Total := CountNodes(Data);
    var Graph := TNodeGraph.Create;
    try
      var Pending := TStack<TJsonBuildItem>.Create;
      try
        var Item: TJsonBuildItem;
        Item.Parent := nil;
        Item.Data := Data;
        Item.Name := 'root';
        Item.Depth := 0;
        Item.Index := 0;
        Item.ParentIsArray := False;
        Pending.Push(Item);
        var Processed: Int64 := 0;
        var Row := 0;
        while Pending.Count > 0 do
        begin
          CheckCancelled;
          Item := Pending.Pop;
          var Node := CreateNode(Item, Row);
          Node.ZOrder := Graph.Nodes.Count + 1;
          Graph.AddNode(Node, True);
          if Item.Parent <> nil then
          begin
            Inc(Row);
            Graph.AddLink(TNodeLink.Create(Item.Parent.FindPinByName('Value'),
              Node.FindPinByName('JSON')));
          end;
          var Child: TJsonBuildItem;
          Child.Parent := Node;
          Child.ParentIsArray := Item.Data is TJSONArray;
          Child.Depth := Item.Depth + 1;
          if Item.Data is TJSONObject then
          begin
            var Obj := TJSONObject(Item.Data);
            for var I := Obj.Count - 1 downto 0 do
            begin
              CheckCancelled;
              Child.Data := Obj.Pairs[I].JsonValue;
              Child.Name := Obj.Pairs[I].JsonString.Value;
              Child.Index := I;
              Pending.Push(Child);
            end;
          end
          else if Item.Data is TJSONArray then
          begin
            var Arr := TJSONArray(Item.Data);
            for var I := Arr.Count - 1 downto 0 do
            begin
              CheckCancelled;
              Child.Data := Arr.Items[I];
              Child.Name := 'Item ' + I.ToString;
              Child.Index := I;
              Pending.Push(Child);
            end;
          end;
          Inc(Processed);
          FProgress(0.1 + 0.85 * Processed / Total, 'Graph building');
        end;
        for var I := 0 to Graph.Nodes.Count - 1 do
        begin
          CheckCancelled;
          var Node := Graph.Nodes[I];
          Node.Height := 0;
        end;
        CheckCancelled;
        Result := Graph;
        Graph := nil;
      finally
        Pending.Free;
      end;
    finally
      Graph.Free;
    end;
  finally
    Data.Free;
  end;
end;

{ TJsonImportDelivery: UI thread only }

constructor TJsonImportDelivery.Create(AOwner: TJsonNodeEditor; AWorker: TThread);
begin
  inherited Create;
  FOwner := AOwner;
  FWorker := AWorker;
end;

procedure TJsonImportDelivery.Cancel;
begin
  FOwner := nil;
  FWorker := nil;
end;

procedure TJsonImportDelivery.Deliver;
begin
  if FOwner <> nil then
    FOwner.FinishImport(FWorker);
end;

{ TJsonImportThread }

constructor TJsonImportThread.Create(AOwner: TJsonNodeEditor; const Value, FileName: string);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FOwner := AOwner;
  FDelivery := TJsonImportDelivery.Create(AOwner, Self);
  FValue := Value;
  FFileName := FileName;
end;

destructor TJsonImportThread.Destroy;
begin
  if FDelivery <> nil then
    FDelivery.Cancel;
  Terminate;
  ShutdownThread;
  FResult.Free;
  inherited Destroy;
end;

function TJsonImportThread.Cancelled: Boolean;
begin
  Result := Terminated;
end;

function TJsonImportThread.ReadInput: string;
begin
  if FFileName = '' then
    Exit(FValue);
  FOwner.SetProgress(0, 'Reading file');
  var Reader := TStreamReader.Create(FFileName, TEncoding.UTF8, True);
  try
    var Text := TStringBuilder.Create;
    try
      var Buffer: TArray<Char>;
      SetLength(Buffer, 32768);
      while not Reader.EndOfStream do
      begin
        if Terminated then
          raise EJsonImportCancelled.Create('JSON import cancelled');
        var Count := Reader.Read(Buffer, 0, Length(Buffer));
        Text.Append(Buffer, 0, Count);
      end;
      Result := Text.ToString;
    finally
      Text.Free;
    end;
  finally
    Reader.Free;
  end;
end;

procedure TJsonImportThread.Execute;
begin
  try
    if not Terminated then
    begin
      var Value := ReadInput;
      var Builder := TJsonGraphBuilder.Create(Self, FOwner.SetProgress);
      try
        FResult := Builder.Build(Value);
        FOwner.SetProgress(0.98, 'Ready to publish');
      finally
        Builder.Free;
      end;
    end;
  except
    on E: EJsonImportCancelled do ;
    on E: Exception do
      FErrorMessage := E.Message;
  end;
  FValue := '';
  var Delivery := FDelivery;
  Queue(
    procedure
    begin
      Delivery.Deliver;
    end);
end;

{ TJsonNodeEditor: import lifecycle (main thread only) }

destructor TJsonNodeEditor.Destroy;
begin
  FOnImportFinished := nil;
  CancelImportAndWait;
  FProgressLock.Free;
  inherited Destroy;
end;

procedure TJsonNodeEditor.SetProgress(Value: Single; const Msg: string);
begin
  FProgressLock.Acquire;
  try
    inherited SetProgress(Value, Msg);
  finally
    FProgressLock.Release;
  end;
end;

function TJsonNodeEditor.GetProgress: Single;
begin
  FProgressLock.Acquire;
  try
    Result := inherited GetProgress;
  finally
    FProgressLock.Release;
  end;
end;

function TJsonNodeEditor.GetProgressMsg: string;
begin
  FProgressLock.Acquire;
  try
    Result := inherited GetProgressMsg;
  finally
    FProgressLock.Release;
  end;
end;

procedure TJsonNodeEditor.CancelImport;
begin
  if FImportThread <> nil then
    FImportThread.Terminate;
end;

procedure TJsonNodeEditor.CancelImportAndWait;
begin
  var Worker := FImportThread;
  FImportThread := nil;
  FLoading := False;
  if Worker <> nil then
  begin
    Worker.Terminate;
    TThread.RemoveQueuedEvents(Worker);
    Worker.Free;
  end;
end;

procedure TJsonNodeEditor.StartImport(const Value, FileName: string);
begin
  if TThread.CurrentThread.ThreadID <> MainThreadID then
    raise EInvalidOperation.Create('JSON import must be started on the main thread');
  CancelImportAndWait;
  SetProgress(0, 'Starting');
  var Worker := TJsonImportThread.Create(Self, Value, FileName);
  FImportThread := Worker;
  FLoading := True;
  try
    Worker.Start;
  except
    CancelImportAndWait;
    raise;
  end;
end;

procedure TJsonNodeEditor.LoadFromStringAsync(const Value: string);
begin
  StartImport(Value, '');
end;

procedure TJsonNodeEditor.LoadFromFileAsync(const FileName: string);
begin
  if FileName.IsEmpty then
    raise EArgumentException.Create('JSON file name is empty');
  StartImport('', FileName);
end;

procedure TJsonNodeEditor.FinishImport(AThread: TThread);
begin
  // A cancelled/superseded operation must never publish or notify the form.
  if FImportThread <> AThread then
    Exit;
  var Worker := TJsonImportThread(AThread);
  var Success := False;
  var ErrorMessage := Worker.FErrorMessage;
  try
    if not Worker.Cancelled and (ErrorMessage = '') and (Worker.FResult <> nil) then
    begin
      try
        FNodeEditor.LoadPreparedGraph(Worker.FResult);
        SetProgress(1, 'Done');
        Success := True;
      except
        on E: Exception do
          ErrorMessage := E.Message;
      end;
    end;
  finally
    // After the exchange this owns the old document; dispose it on the UI thread.
    FreeAndNil(Worker.FResult);
    FLoading := False;
  end;
  if Assigned(FOnImportFinished) then
    FOnImportFinished(Self, Success, ErrorMessage);
end;

procedure TJsonNodeEditor.LoadFromString(const Value: string);
begin
  if TThread.CurrentThread.ThreadID <> MainThreadID then
    raise EInvalidOperation.Create('Use asynchronous JSON import from the main thread');
  CancelImportAndWait;
  if Value.Trim.IsEmpty then
    Exit;
  FLoading := True;
  try
    var Builder := TJsonGraphBuilder.Create(nil, SetProgress);
    try
      var Graph := Builder.Build(Value);
      try
        FNodeEditor.LoadPreparedGraph(Graph);
        SetProgress(1, 'Done');
      finally
        Graph.Free;
      end;
    finally
      Builder.Free;
    end;
  finally
    FLoading := False;
  end;
end;

function TJsonNodeEditor.SaveToString(const Formatted: Boolean): string;
var
  Data: TJSONValue;
begin
  Result := '';

  // New imports store the complete document in their first runtime node.
  for var Index := 0 to FNodeEditor.Graph.Nodes.Count - 1 do
    if FNodeEditor.Graph.Nodes[Index] is TJSONValueNode then
    begin
      var Node := FNodeEditor.Graph.Nodes[Index];
      var Context := TNodeExecutionContext.Create(FNodeEditor.Graph);
      try
        var Value := FNodeEditor.Graph.EvaluatePinValue(Node.FindPinByName('Value'), Context);
        Data := TJSONValue.ParseJSONValue(Value.AsString);
        try
          if Formatted then
            Result := Data.Format
          else
            Result := Data.ToJSON;
        finally
          Data.Free;
        end;
      finally
        Context.Free;
      end;
      Exit;
    end;

end;

end.
