unit FMX.NodeEditor.Parser.JSON;

interface

uses
  System.Classes, System.SysUtils, System.SyncObjs, System.Types, FMX.Controls, FMX.Dialogs,
  System.JSON, FMX.NodeEditor, FMX.NodeEditor.Node, System.Generics.Collections,
  FMX.NodeEditor.Types, FMX.NodeEditor.Parser, FMX.NodeEditor.Graph;

{$SCOPEDENUMS ON}

type
  TJSONNodeKind = (&Object, &Array, &String, Number, Boolean, Null);

  TJsonNode = class(TCustomNode)
  private
    FJsonKind: TJSONNodeKind;
  public
    JsonName: string;

    constructor Create; override;

    procedure SetupPins; override;

    function AddJsonChildOutput(const AName: string): TNodePin;
    function AddJsonInput: TNodePin;
    function GetMainOutput: TNodePin;

    procedure SaveToJSON(AObj: TJSONObject); override;
    procedure LoadFromJSON(AObj: TJSONValue; DataOnly: Boolean; UseAlphaColor: Boolean); override;

    property JsonKind: TJSONNodeKind read FJsonKind write FJsonKind;
  end;

  TJsonObjectNode = class(TJsonNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  end;

  TJsonArrayNode = class(TJsonNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  end;

  TJsonStringNode = class(TJsonNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  end;

  TJsonNumberNode = class(TJsonNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  end;

  TJsonBooleanNode = class(TJsonNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  end;

  TJsonNullNode = class(TJsonNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  end;

  TJsonImportFinishedEvent = procedure(Sender: TObject; Success: Boolean;
    const ErrorMessage: string) of object;

  TJsonNodeEditor = class(TGraphParser)
  private
    FNodeEditor: TNodeEditor;
    FLoading: Boolean;
    FImportThread: TThread;
    FProgressLock: TCriticalSection;
    FOnImportFinished: TJsonImportFinishedEvent;
    procedure RegisterJsonNodes;
    procedure StartImport(const Value, FileName: string);
    procedure FinishImport(AThread: TThread);
    function FindLinkedChildNode(AFromPin: TNodePin): TJsonNode;
    function BuildJSONFromNode(ANode: TJsonNode): TJSONValue;
    function GetRootJsonNode: TJsonNode;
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
  System.IOUtils, System.Math;

type
  EJsonImportCancelled = class(EAbort);
  TJsonBuildProgress = procedure(Value: Single; const Msg: string) of object;

  TJsonBuildItem = record
    Parent: TJsonNode;
    Data: TJSONValue;
    Name: string;
    Depth, Index: Integer;
  end;

  TJsonGraphBuilder = class
  private
    FWorker: TThread;
    FProgress: TJsonBuildProgress;
    procedure CheckCancelled;
    function CreateNode(const Item: TJsonBuildItem; Row: Integer): TJsonNode;
    function CountNodes(Data: TJSONValue): Int64;
  public
    constructor Create(AWorker: TThread; AProgress: TJsonBuildProgress);
    function Build(const Value: string): TNodeGraph;
  end;

  TJsonImportThread = class(TThread)
  private
    FOwner: TJsonNodeEditor;
    FValue, FFileName, FErrorMessage: string;
    FResult: TNodeGraph;
    function ReadInput: string;
    procedure Deliver;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TJsonNodeEditor; const Value, FileName: string);
    destructor Destroy; override;
    function Cancelled: Boolean;
  end;

function JsonKindToStr(AKind: TJSONNodeKind): string;
begin
  case AKind of
    TJSONNodeKind.object:
      Result := 'object';
    TJSONNodeKind.array:
      Result := 'array';
    TJSONNodeKind.string:
      Result := 'string';
    TJSONNodeKind.Number:
      Result := 'number';
    TJSONNodeKind.Boolean:
      Result := 'boolean';
    TJSONNodeKind.Null:
      Result := 'null';
  else
    Result := 'null';
  end;
end;

function StrToJsonKind(const S: string): TJSONNodeKind;
begin
  if SameText(S, 'object') then
    Result := TJSONNodeKind.object
  else if SameText(S, 'array') then
    Result := TJSONNodeKind.array
  else if SameText(S, 'string') then
    Result := TJSONNodeKind.string
  else if SameText(S, 'number') then
    Result := TJSONNodeKind.Number
  else if SameText(S, 'boolean') then
    Result := TJSONNodeKind.Boolean
  else
    Result := TJSONNodeKind.Null;
end;

function JSONTypeToJsonKind(AData: TJSONValue): TJSONNodeKind;
begin
  if AData = nil then
    Exit(TJSONNodeKind.Null);

  if AData is TJSONObject then
    Exit(TJSONNodeKind.object)
  else if AData is TJSONArray then
    Exit(TJSONNodeKind.array)
  else if AData is TJSONString then
    Exit(TJSONNodeKind.string)
  else if AData is TJSONNumber then
    Exit(TJSONNodeKind.Number)
  else if AData is TJSONBool then
    Exit(TJSONNodeKind.Boolean)
  else if AData is TJSONNull then
    Exit(TJSONNodeKind.Null)
  else
    Result := TJSONNodeKind.Null;
end;

{ TJsonNode }

constructor TJsonNode.Create;
begin
  inherited;
  NodeType := 'json.base';
  JsonName := '';
  FJsonKind := TJSONNodeKind.Null;
  HeaderColor := $FFD8D8D8;
  BodyColor := $FFFFFFFF;
  Width := 220;
  Height := 120;
end;

procedure TJsonNode.SetupPins;
begin
  ClearPins;
end;

function TJsonNode.AddJsonInput: TNodePin;
begin
  Result := AddInputPin('In', TNodeValueKind.JSON, False, TPinKind.Data);
  Result.DisplayName := 'In';
  //Result.PinType.Color := $FFFFAA44;
end;

function TJsonNode.GetMainOutput: TNodePin;
begin
  if OutputCount > 0 then
    Result := GetOutput(0)
  else
    Result := AddOutputPin('Value', TNodeValueKind.JSON, False, TPinKind.Data);

  //Result.PinType.Color := $FFFFAA44;
end;

function TJsonNode.AddJsonChildOutput(const AName: string): TNodePin;
begin
  Result := AddOutputPin(AName, TNodeValueKind.JSON, False, TPinKind.Data);
  Result.DisplayName := AName;
  //Result.PinType.Color := $FFFFAA44;
end;

procedure TJsonNode.SaveToJSON(AObj: TJSONObject);
begin
  inherited SaveToJSON(AObj);
  AObj.AddPair('jsonName', JsonName);
  AObj.AddPair('jsonKind', JsonKindToStr(FJsonKind));
end;

procedure TJsonNode.LoadFromJSON(AObj: TJSONValue; DataOnly: Boolean; UseAlphaColor: Boolean);
begin
  inherited;
  JsonName := AObj.GetValue('jsonName', '');
  FJsonKind := StrToJsonKind(AObj.GetValue('jsonKind', 'null'));
end;

{ TJsonObjectNode }

constructor TJsonObjectNode.Create;
begin
  inherited;
  NodeType := 'json.object';
  FJsonKind := TJSONNodeKind.object;
  HeaderColor := $FF8C5700;
  Width := 240;
  Height := 120;
end;

procedure TJsonObjectNode.SetupPins;
begin
  ClearPins;
  AddJsonInput;
  AddOutputPin('Object', TNodeValueKind.JSON, False, TPinKind.Data);
end;

{ TJsonArrayNode }

constructor TJsonArrayNode.Create;
begin
  inherited;
  NodeType := 'json.array';
  FJsonKind := TJSONNodeKind.array;
  HeaderColor := $FF830D0D;
  Width := 240;
  Height := 120;
end;

procedure TJsonArrayNode.SetupPins;
begin
  ClearPins;
  AddJsonInput;
  AddOutputPin('Array', TNodeValueKind.JSON, False, TPinKind.Data);
end;

{ TJsonStringNode }

constructor TJsonStringNode.Create;
begin
  inherited;
  NodeType := 'json.string';
  FJsonKind := TJSONNodeKind.string;
  HeaderColor := $FF0046AE;
  Width := 220;
  Height := 95;
end;

procedure TJsonStringNode.SetupPins;
var
  V: TNodeValue;
begin
  ClearPins;
  AddJsonInput;
  AddOutputPin('String', TNodeValueKind.JSON, False, TPinKind.Data);

  V := AddValue('value', TNodeValueKind.string);
  V.StringValue := '';
end;

{ TJsonNumberNode }

constructor TJsonNumberNode.Create;
begin
  inherited;
  NodeType := 'json.number';
  FJsonKind := TJSONNodeKind.Number;
  HeaderColor := $FF9D0068;
  Width := 220;
  Height := 95;
end;

procedure TJsonNumberNode.SetupPins;
var
  V: TNodeValue;
begin
  ClearPins;
  AddJsonInput;
  AddOutputPin('Number', TNodeValueKind.JSON, False, TPinKind.Data);

  V := AddValue('value', TNodeValueKind.Float);
  V.FloatValue := 0;
end;

{ TJsonBooleanNode }

constructor TJsonBooleanNode.Create;
begin
  inherited;
  NodeType := 'json.boolean';
  FJsonKind := TJSONNodeKind.Boolean;
  HeaderColor := $FFA63C00;
  Width := 220;
  Height := 95;
end;

procedure TJsonBooleanNode.SetupPins;
var
  V: TNodeValue;
begin
  ClearPins;
  AddJsonInput;
  AddOutputPin('Boolean', TNodeValueKind.JSON, False, TPinKind.Data);

  V := AddValue('value', TNodeValueKind.Boolean);
  V.BooleanValue := False;
end;

{ TJsonNullNode }

constructor TJsonNullNode.Create;
begin
  inherited;
  NodeType := 'json.null';
  FJsonKind := TJSONNodeKind.Null;
  HeaderColor := $FF4F4F4F;
  Width := 200;
  Height := 80;
end;

procedure TJsonNullNode.SetupPins;
begin
  ClearPins;
  AddJsonInput;
  AddOutputPin('Null', TNodeValueKind.JSON, False, TPinKind.Data);
end;

{ TJsonNodeEditor }

constructor TJsonNodeEditor.Create(AEditor: TNodeEditor);
begin
  inherited Create(AEditor);
  FProgressLock := TCriticalSection.Create;
  FNodeEditor := AEditor;
  RegisterJsonNodes;
end;

procedure TJsonNodeEditor.RegisterJsonNodes;
begin
  FNodeEditor.Graph.Registry.RegisterNodeEx(
    'json.object',
    'JSON Object',
    'JSON',
    'JSON object node.',
    'json,object,dictionary,map',
    'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1',
    TJsonObjectNode,
    $FF8C5700
  );

  FNodeEditor.Graph.Registry.RegisterNodeEx(
    'json.array',
    'JSON Array',
    'JSON',
    'JSON array node.',
    'json,array,list',
    'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1',
    TJsonArrayNode,
    $FF830D0D
  );

  FNodeEditor.Graph.Registry.RegisterNodeEx(
    'json.string',
    'JSON String',
    'JSON',
    'JSON string value.',
    'json,string,text',
    'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1',
    TJsonStringNode,
    $FF0046AE
  );

  FNodeEditor.Graph.Registry.RegisterNodeEx(
    'json.number',
    'JSON Number',
    'JSON',
    'JSON number value.',
    'json,number,float,int',
    'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1',
    TJsonNumberNode,
    $FF9D0068
  );

  FNodeEditor.Graph.Registry.RegisterNodeEx(
    'json.boolean',
    'JSON Boolean',
    'JSON',
    'JSON boolean value.',
    'json,bool,boolean,true,false',
    'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1',
    TJsonBooleanNode,
    $FFA63C00
  );

  FNodeEditor.Graph.Registry.RegisterNodeEx(
    'json.null',
    'JSON Null',
    'JSON',
    'JSON null value.',
    'json,null',
    'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1',
    TJsonNullNode,
    $FF4F4F4F
  );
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

function TJsonGraphBuilder.CreateNode(const Item: TJsonBuildItem; Row: Integer): TJsonNode;
begin
  CheckCancelled;
  // Concrete, detached JSON nodes only: no access to the live editor or registry.
  if Item.Data is TJSONObject then
    Result := TJsonObjectNode.Create
  else if Item.Data is TJSONArray then
    Result := TJsonArrayNode.Create
  else if Item.Data is TJSONString then
    Result := TJsonStringNode.Create
  else if Item.Data is TJSONNumber then
    Result := TJsonNumberNode.Create
  else if Item.Data is TJSONBool then
    Result := TJsonBooleanNode.Create
  else
    Result := TJsonNullNode.Create;
  try
    Result.SetupPins;
    Result.JsonName := Item.Name;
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
    case Result.JsonKind of
      TJSONNodeKind.Object: Result.Title := Item.Name + ': Object';
      TJSONNodeKind.Array:
        begin
          Result.Title := Item.Name + ': Array';
          Result.Collapsed := True;
        end;
      TJSONNodeKind.String:
        begin
          Result.Title := Item.Name + ': String';
          Result.FindValue('value').StringValue := Item.Data.Value;
        end;
      TJSONNodeKind.Number:
        begin
          Result.Title := Item.Name + ': Number';
          Result.FindValue('value').FloatValue := TJSONNumber(Item.Data).AsDouble;
        end;
      TJSONNodeKind.Boolean:
        begin
          Result.Title := Item.Name + ': Boolean';
          Result.FindValue('value').BooleanValue := TJSONBool(Item.Data).AsBoolean;
        end;
      TJSONNodeKind.Null: Result.Title := Item.Name + ': Null';
    end;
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
            var ParentOut := Item.Parent.AddJsonChildOutput(Item.Name);
            if Item.Parent.JsonKind = TJSONNodeKind.Array then
              ParentOut.DisplayName := '[Item ' + Item.Index.ToString + ']';
            Graph.AddLink(TNodeLink.Create(ParentOut, Node.GetInput(0)));
          end;
          var Child: TJsonBuildItem;
          Child.Parent := Node;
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
          Node.Height := Node.HeaderHeight + Max(Node.InputCount, Node.OutputCount) * 40;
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

{ TJsonImportThread }

constructor TJsonImportThread.Create(AOwner: TJsonNodeEditor; const Value, FileName: string);
begin
  inherited Create(True);
  FreeOnTerminate := False;
  FOwner := AOwner;
  FValue := Value;
  FFileName := FileName;
end;

destructor TJsonImportThread.Destroy;
begin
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
  Queue(Deliver);
end;

procedure TJsonImportThread.Deliver;
begin
  FOwner.FinishImport(Self);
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

function TJsonNodeEditor.FindLinkedChildNode(AFromPin: TNodePin): TJsonNode;
var
  I: integer;
  L: TNodeLink;
begin
  Result := nil;

  if AFromPin = nil then
    Exit;

  for I := 0 to FNodeEditor.Graph.Links.Count - 1 do
  begin
    L := FNodeEditor.Graph.Links[I];

    if L.FromPin = AFromPin then
    begin
      if (L.ToPin <> nil) and (L.ToPin.OwnerNode is TJsonNode) then
        Exit(TJsonNode(L.ToPin.OwnerNode));
    end;
  end;
end;

function TJsonNodeEditor.BuildJSONFromNode(ANode: TJsonNode): TJSONValue;
var
  Obj: TJSONObject;
  Arr: TJSONArray;
  I: integer;
  P: TNodePin;
  ChildNode: TJsonNode;
  V: TNodeValue;
begin
  Result := nil;

  if ANode = nil then
    Exit(TJSONNull.Create);

  case ANode.JsonKind of
    TJSONNodeKind.object:
      begin
        Obj := TJSONObject.Create;

        for I := 1 to ANode.OutputCount - 1 do
        begin
          P := ANode.GetOutput(I);
          ChildNode := FindLinkedChildNode(P);

          if ChildNode <> nil then
            Obj.AddPair(P.Name, BuildJSONFromNode(ChildNode))
          else
            Obj.AddPair(P.Name, TJSONNull.Create);
        end;

        Result := Obj;
      end;
    TJSONNodeKind.array:
      begin
        Arr := TJSONArray.Create;

        for I := 1 to ANode.OutputCount - 1 do
        begin
          P := ANode.GetOutput(I);
          ChildNode := FindLinkedChildNode(P);

          if ChildNode <> nil then
            Arr.AddElement(BuildJSONFromNode(ChildNode))
          else
            Arr.AddElement(TJSONNull.Create);
        end;

        Result := Arr;
      end;
    TJSONNodeKind.string:
      begin
        V := ANode.FindValue('value');
        if V <> nil then
          Result := TJSONString.Create(V.StringValue)
        else
          Result := TJSONString.Create('');
      end;
    TJSONNodeKind.Number:
      begin
        V := ANode.FindValue('value');
        if V <> nil then
          Result := TJSONNumber.Create(V.FloatValue)
        else
          Result := TJSONNumber.Create(0);
      end;
    TJSONNodeKind.Boolean:
      begin
        V := ANode.FindValue('value');
        if V <> nil then
          Result := TJSONBool.Create(V.BooleanValue)
        else
          Result := TJSONBool.Create(False);
      end;
    TJSONNodeKind.Null:
      Result := TJSONNull.Create;
  end;

  if Result = nil then
    Result := TJSONNull.Create;
end;

function TJsonNodeEditor.GetRootJsonNode: TJsonNode;
var
  I: integer;
  N: TCustomNode;
begin
  Result := nil;

  for I := 0 to FNodeEditor.Graph.Nodes.Count - 1 do
  begin
    N := FNodeEditor.Graph.Nodes[I];

    if N is TJsonNode then
    begin
      if SameText(TJsonNode(N).JsonName, 'root') then
        Exit(TJsonNode(N));
    end;
  end;

  for I := 0 to FNodeEditor.Graph.Nodes.Count - 1 do
  begin
    N := FNodeEditor.Graph.Nodes[I];

    if N is TJsonNode then
      Exit(TJsonNode(N));
  end;
end;

function TJsonNodeEditor.SaveToString(const Formatted: Boolean): string;
var
  RootNode: TJsonNode;
  Data: TJSONValue;
begin
  Result := '';

  RootNode := GetRootJsonNode;
  if RootNode = nil then
    Exit;

  Data := BuildJSONFromNode(RootNode);
  try
    if Formatted then
      Result := Data.Format
    else
      Result := Data.ToJSON;
  finally
    Data.Free;
  end;
end;

end.

