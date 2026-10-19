program NodeEditorRegression;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Types, System.UITypes, System.Rtti, System.JSON,
  System.Diagnostics, System.Generics.Collections, System.IOUtils,
  FMX.Forms, FMX.Graphics, FMX.NodeEditor.Types, FMX.NodeEditor.Node,
  FMX.NodeEditor.Graph, FMX.NodeEditor.Graph.Command, FMX.NodeEditor.Controller,
  FMX.NodeEditor.Executor.Runtime, FMX.NodeEditor.Executor.Thread,
  FMX.NodeEditor.Debugger, FMX.NodeEditor.Debug.Intf,
  FMX.NodeEditor.Node.Engineering, FMX.NodeEditor.Node.ControlFlow,
  FMX.NodeEditor.Parser.JSON, FMX.NodeEditor, NodeEditor.Main,
  NodeEditor.Frame.Progress, WinUI3.Frame.Inner.Dialog,
  FMX.NodeEditor.Form.Search, FMX.ListBox;

type
  TProbeNode = class(TExecutableNode)
  public
    Count: Integer;
    constructor Create; override;
    procedure SetupPins; override;
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

  TCompatibilityNode = class(TCustomNode)
  public
    procedure SetupPins; override;
  end;

  TObserver = class
  public
    RemovedCount, Pauses, Mode, Completions, Imports: Integer;
    ImportSuccess, ImportOnMainThread: Boolean;
    ImportError: string;
    LastPaused: TCustomNode;
    Thread: TGraphExecutionThread;
    procedure Removed(Sender: TObject; Link: TNodeLink);
    procedure Completed(Sender: TObject; Success: Boolean; const ErrorMessage: string);
    procedure Imported(Sender: TObject; Success: Boolean; const ErrorMessage: string);
    procedure Paused(Sender: TObject; Node: TCustomNode; Pin: TNodePin;
      Context: INodeExecutionContext);
  end;

var
  Failures: Integer;

procedure Check(Condition: Boolean; const Message: string);
begin
  if not Condition then
    raise Exception.Create(Message);
end;

constructor TProbeNode.Create;
begin
  inherited;
  NodeType := 'probe';
  Width := 180;
  Height := 300;
end;

procedure TProbeNode.SetupPins;
begin
  ClearPins;
  AddExecPins;
  AddInputPin('In', TNodeValueKind.Integer, False, TPinKind.Data);
  AddOutputPin('Value', TNodeValueKind.Integer, False, TPinKind.Data);
end;

procedure TProbeNode.Execute(AContext: TNodeExecutionContext);
begin
  Inc(Count);
  AContext.SetOutputValue(FindPinByName('Value'), MakeIntValue(Count));
  AContext.SelectExecOutput(FExecOut);
end;

procedure TObserver.Removed(Sender: TObject; Link: TNodeLink);
begin
  Check((Link.Id <> '') and (Link.FromPin.OwnerNode <> nil), 'Removed link must remain alive during notification');
  Inc(RemovedCount);
end;

procedure TObserver.Completed(Sender: TObject; Success: Boolean; const ErrorMessage: string);
begin
  Inc(Completions);
end;

procedure TObserver.Imported(Sender: TObject; Success: Boolean; const ErrorMessage: string);
begin
  Inc(Imports);
  ImportSuccess := Success;
  ImportError := ErrorMessage;
  ImportOnMainThread := TThread.CurrentThread.ThreadID = MainThreadID;
end;

procedure TObserver.Paused(Sender: TObject; Node: TCustomNode; Pin: TNodePin;
  Context: INodeExecutionContext);
begin
  Inc(Pauses);
  LastPaused := Node;
  if Pauses = 1 then
    case Mode of
      1: Thread.StepInto;
      2: Thread.StepOver;
    end;
end;

function NewGraph: TNodeGraph;
begin
  Result := TNodeGraph.Create;
  Result.Registry.RegisterNode('probe', 'Probe', TProbeNode);
  RegisterEngineeringNodes(Result.Registry);
  RegisterControlFlowNodes(Result.Registry);
end;

procedure TCompatibilityNode.SetupPins;
begin
  ClearPins;
  if NodeType = 'compat_empty' then
    Exit;
  if NodeType = 'compat_comment' then
    VisualKind := TNodeVisualKind.Comment;
  var Kind := if NodeType.Contains('_exec') then TPinKind.Exec else TPinKind.Data;
  var ValueKind := TNodeValueKind.Float;
  if NodeType.Contains('_int') then
    ValueKind := TNodeValueKind.Integer
  else if NodeType.Contains('_string') then
    ValueKind := TNodeValueKind.String;
  var Pin := if NodeType.Contains('_out_') then
    AddOutputPin('Candidate', ValueKind, NodeType.Contains('_any'), Kind) else
    AddInputPin('Candidate', ValueKind, NodeType.Contains('_any'), Kind);
  if NodeType.Contains('_wild') then
    Include(Pin.PinType.Flags, TPinTypeFlag.Wildcard);
  Pin.Hidden := NodeType.Contains('_pin_hidden');
  if NodeType.Contains('_busy') then
  begin
    Pin.Connected := True;
    Pin.AllowMultipleConnections := False;
  end;
  if NodeType.Contains('_multi') then
  begin
    Pin.Connected := True;
    Pin.AllowMultipleConnections := True;
  end;
end;

procedure RegisterCompatibilityNodes(G: TNodeGraph);
begin
  for var NodeType in ['compat_in_float', 'compat_in_int', 'compat_in_string',
    'compat_out_float', 'compat_out_int', 'compat_out_string', 'compat_in_exec',
    'compat_out_exec', 'compat_in_any', 'compat_out_any', 'compat_in_wild',
    'compat_in_pin_hidden', 'compat_out_pin_hidden', 'compat_in_busy',
    'compat_out_busy', 'compat_in_multi', 'compat_out_multi',
    'compat_empty', 'compat_comment', 'compat_definition_hidden'] do
    G.Registry.RegisterNodeEx(NodeType, NodeType, 'Compatibility', 'Pin compatibility',
      'pin,compatibility', '', TCompatibilityNode, TAlphaColors.Gray,
      NodeType = 'compat_definition_hidden');
end;

function SearchHasType(Form: TFormNodeEditorSearch; const NodeType: string): Boolean;
begin
  Result := False;
  for var I := 0 to Form.ListBoxItems.Count - 1 do
    if Form.ListBoxItems.ListItems[I].TagString = NodeType then
      Exit(True);
end;

function AddProbe(Graph: TNodeGraph): TProbeNode;
begin
  Result := Graph.Registry.CreateNode('probe', TPointF.Zero) as TProbeNode;
  Graph.AddNode(Result);
end;

procedure Connect(Graph: TNodeGraph; A, B: TCustomNode);
begin
  Graph.AddLink(TNodeLink.Create(A.FindPinByName('Value'), B.FindPinByName('In')));
end;

procedure TestCompatibleNodeTypes;
begin
  var G := NewGraph;
  try
    RegisterCompatibilityNodes(G);
    var SourceNode := AddProbe(G);
    var Source := SourceNode.FindPinByName('Value');
    Source.PinType.TypeId := TNodeValueKind.Float;
    var Before := G.CaptureJSONText;
    var Types := G.GetCompatibleNodesForPin(Source);
    try
      Check((Types.IndexOf('compat_in_float') >= 0) and (Types.IndexOf('compat_in_int') >= 0), 'Numeric compatibility');
      Check((Types.IndexOf('compat_in_any') >= 0) and (Types.IndexOf('compat_in_wild') >= 0), 'Any and wildcard compatibility');
      Check(Types.IndexOf('compat_in_multi') >= 0, 'Occupied multi-connection target remains available');
      for var Invalid in ['compat_out_float', 'compat_in_string', 'compat_in_exec',
        'compat_in_busy', 'compat_in_pin_hidden', 'compat_definition_hidden', 'compat_comment', 'compat_empty'] do
        Check(Types.IndexOf(Invalid) < 0, 'Excluded candidate: ' + Invalid);
    finally
      Types.Free;
    end;
    Check(Before = G.CaptureJSONText, 'Compatibility enumeration does not change the graph');
    var Controller := TNodeEditorController.Create(G);
    try
      SourceNode.VisualKind := TNodeVisualKind.Reroute;
      SourceNode.NodeType := 'compat_in_busy';
      var AutoNode := Controller.CreateCompatibleNodeForPin(Source, TPointF.Zero);
      try
        Check(AutoNode = nil, 'Automatic reroute creation checks target capacity');
      finally
        AutoNode.Free;
      end;
      SourceNode.VisualKind := TNodeVisualKind.Normal;
      SourceNode.NodeType := 'probe';
    finally
      Controller.Free;
    end;
    Source.Kind := TPinKind.Exec;
    FreeAndNil(Source.PinType);
    Types := G.GetCompatibleNodesForPin(Source);
    try
      Check(Types.IndexOf('compat_in_exec') >= 0, 'Exec matches exec without a data type');
      Check((Types.IndexOf('compat_in_any') < 0) and (Types.IndexOf('compat_out_exec') < 0), 'Exec does not match Data or same direction');
    finally
      Types.Free;
    end;
    Source.Kind := TPinKind.Data;
    Types := G.GetCompatibleNodesForPin(Source);
    try
      Check(Types.Count = 0, 'Missing Data type is rejected safely');
    finally
      Types.Free;
    end;
    Source.PinType := TNodePinType.Create(True, TNodeValueKind.Null);
    Types := G.GetCompatibleNodesForPin(Source);
    try
      Check((Types.IndexOf('compat_in_string') >= 0) and (Types.IndexOf('compat_in_int') >= 0), 'Wildcard source accepts different Data types');
      Check(Types.IndexOf('compat_in_exec') < 0, 'Wildcard source still respects pin kind');
    finally
      Types.Free;
    end;
    Source.Hidden := True;
    Types := G.GetCompatibleNodesForPin(Source);
    try
      Check(Types.Count = 0, 'Hidden source has no candidates');
    finally
      Types.Free;
    end;
    Source := SourceNode.FindPinByName('In');
    var Upstream := AddProbe(G);
    Connect(G, Upstream, SourceNode);
    Check(not Source.Connected, 'Model test does not rely on editor Connected flags');
    Types := G.GetCompatibleNodesForPin(Source);
    try
      Check(Types.Count = 0, 'Occupied single input has no candidates');
    finally
      Types.Free;
    end;
    Source.AllowMultipleConnections := True;
    Types := G.GetCompatibleNodesForPin(Source);
    try
      Check((Types.IndexOf('compat_out_int') >= 0) and (Types.IndexOf('compat_out_float') >= 0), 'Reverse drag and multi-connection source');
      Check((Types.IndexOf('compat_in_int') < 0) and (Types.IndexOf('compat_out_busy') < 0), 'Reverse drag checks direction and target output capacity');
    finally
      Types.Free;
    end;
    Source.AllowMultipleConnections := False;
    G.RemoveLink(G.Links[0]);
    Source.Connected := True;
    Check(G.IsPinAvailable(Source), 'Actual graph links take precedence over a stale Connected flag');
  finally
    G.Free;
  end;
end;

procedure TestRemove;
begin
  var G := NewGraph;
  var O := TObserver.Create;
  try
    G.OnLinkRemoved := O.Removed;
    var A := AddProbe(G);
    var B := AddProbe(G);
    Connect(G, A, B);
    G.RemoveLink(G.Links[0]);
    Check((G.Links.Count = 0) and (O.RemovedCount = 1), 'First link removal');
    Check(not G.Nodes.HasEdge(A, B), 'First link DAG removal');
    var C := AddProbe(G);
    Connect(G, A, B);
    Connect(G, C, B);
    Check((G.Links.Count = 1) and (O.RemovedCount = 2), 'Input replacement');
    Check(not G.Nodes.HasEdge(A, B) and G.Nodes.HasEdge(C, B), 'Replacement DAG');
  finally
    G.Free;
    O.Free;
  end;
end;

procedure TestUndoReplacement;
begin
  var G := NewGraph;
  try
    var A := AddProbe(G);
    var B := AddProbe(G);
    var C := AddProbe(G);
    Connect(G, A, B);
    var BeforeJSON := G.CaptureJSONText;
    G.ExecuteCommand(TAddLinkCommand.Create(G, C.FindPinByName('Value'), B.FindPinByName('In')));
    var AfterJSON := G.CaptureJSONText;
    G.Undo;
    Check(G.CaptureJSONText = BeforeJSON, 'Undo must restore replaced link');
    G.Redo;
    Check(G.CaptureJSONText = AfterJSON, 'Redo replacement');
    G.Undo;
    Check(G.CaptureJSONText = BeforeJSON, 'Repeated undo replacement');
  finally
    G.Free;
  end;
end;

procedure TestReconnect;
begin
  var G := NewGraph;
  try
    var A := AddProbe(G);
    var B := AddProbe(G);
    var C := AddProbe(G);
    Connect(G, A, B);
    var L := G.Links[0];
    Check(G.ReconnectLink(L, L.ToPin, C.FindPinByName('In')), 'Reconnect succeeds');
    Check(not G.Nodes.HasEdge(A, B) and G.Nodes.HasEdge(A, C), 'Reconnect updates DAG');
    Connect(G, C, B);
    var BeforeJSON := G.CaptureJSONText;
    Check(not G.ReconnectLink(L, L.FromPin, B.FindPinByName('Value')), 'Reconnect cycle rejected');
    Check(BeforeJSON = G.CaptureJSONText, 'Rejected reconnect preserves graph');
    G.AddLink(TNodeLink.Create(B.FindPinByName('Value'), C.FindPinByName('In')));
    Check(BeforeJSON = G.CaptureJSONText, 'Rejected replacement preserves existing link');
    G.ExecuteCommand(TReconnectLinkCommand.Create(G, L, L.ToPin, B.FindPinByName('In')));
    G.Undo;
    Check(BeforeJSON = G.CaptureJSONText, 'Undo reconnect restores displaced connection');
  finally
    G.Free;
  end;
end;

procedure TestRemovePinAndCancel;
begin
  var G := NewGraph;
  try
    var A := AddProbe(G);
    var B := AddProbe(G);
    var DynamicPin := G.AddDynamicInputPin(B, 'DynamicIn', TNodeValueKind.Integer, False);
    G.AddLink(TNodeLink.Create(A.FindPinByName('Value'), DynamicPin));
    Check(G.RemoveDynamicPin(DynamicPin), 'Remove connected pin');
    Check((G.Links.Count = 0) and not G.Nodes.HasEdge(A, B), 'Pin removal updates DAG');
    var BeforeJSON := G.CaptureJSONText;
    G.ExecuteBegin('Test rollback');
    AddProbe(G);
    G.ExecuteCancel;
    Check(BeforeJSON = G.CaptureJSONText, 'Cancelled transaction restores graph');
    G.ExecuteBegin('Test commit');
    AddProbe(G);
    G.ExecuteEnd;
    Check(G.Nodes.Count = 3, 'ExecuteEnd must preserve committed changes');
    G.Undo;
    Check(BeforeJSON = G.CaptureJSONText, 'Undo committed transaction');
  finally
    G.Free;
  end;
end;

procedure TestFailedLoad;
begin
  var G := NewGraph;
  var C := TNodeEditorController.Create(G);
  try
    var N := G.Registry.CreateNode('probe', TPointF.Zero);
    C.AddNode(N);
    var BeforeJSON := G.CaptureJSONText;
    var UndoCount := G.UndoStack.Count;
    var Z: Double := 2;
    var X: Double := 17;
    var Y: Double := 31;
    for var Invalid in ['{', '{"version":99,"graph":{"nodes":[]}}',
      '{"version":2,"graph":{"nodes":[{"type":"probe"},12]}}',
      '{"version":2,"graph":{"nodes":[],"links":[{"fromPinId":"missing"}]}}'] do
    begin
      var Raised := False;
      try
        C.LoadFromJSONText(Invalid, Z, X, Y);
      except
        on E: Exception do Raised := True;
      end;
      Check(Raised, 'Invalid document rejected');
      Check((G.CaptureJSONText = BeforeJSON) and (G.UndoStack.Count = UndoCount), 'Failed load preserves graph and undo');
      Check((Z = 2) and (X = 17) and (Y = 31), 'Failed load preserves view');
    end;
  finally
    C.Free;
    G.Free;
  end;
end;

procedure TestGitHubGraph;
begin
  var G := NewGraph;
  var C := TNodeEditorController.Create(G);
  try
    var Z, X, Y: Double;
    var FileName := TPath.GetFullPath(TPath.Combine(ExtractFilePath(ParamStr(0)),
      '..\..\github_graph.json'));
    C.LoadFromJSONText(TFile.ReadAllText(FileName), Z, X, Y);
    Check(G.Nodes.Count = 1419, 'GitHub graph preserves all nodes');
    Check(G.Links.Count = 985, 'GitHub graph preserves all distinct links');
    Check(G.CheckInvariants, 'GitHub graph invariants');
    var LinkIds := TDictionary<string, Boolean>.Create;
    try
      for var L in G.Links do
      begin
        Check(not LinkIds.ContainsKey(L.Id), 'GitHub link IDs are unique');
        LinkIds.Add(L.Id, True);
      end;
    finally
      LinkIds.Free;
    end;
    var Saved := G.CaptureJSONText;
    var Data := TJSONObject.ParseJSONValue(Saved) as TJSONObject;
    try
      G.LoadGraphFromJSON(Data, True);
    finally
      Data.Free;
    end;
    Check(G.CaptureJSONText = Saved, 'GitHub graph round trip');
  finally
    C.Free;
    G.Free;
  end;
end;

procedure TestCollapsedHeight;
begin
  var G := NewGraph;
  try
    var N := AddProbe(G);
    N.Height := 420;
    var Id := N.Id;
    N.Collapsed := True;
    var Data := G.SaveGraphToJSON;
    try
      G.LoadGraphFromJSON(Data, True);
    finally
      Data.Free;
    end;
    N := G.FindNodeById(Id) as TProbeNode;
    Check(N.Collapsed, 'Collapsed state restored');
    N.Collapsed := False;
    Check(N.Height = 420, 'Expanded height survives serialization');
  finally
    G.Free;
  end;
end;

procedure TestRuntimeCache;
begin
  var G := NewGraph;
  var C := TNodeExecutionContext.Create(G);
  try
    var V := TGetVariableNode.Create;
    V.SetupPins;
    V.FindValue('Name').StringValue := 'counter';
    G.AddNode(V);
    C.SetVariableInteger('counter', 1);
    Check(NodeValueToIntDef(G.EvaluatePinValue(V.FindPinByName('Value'), C)) = 1, 'First variable read');
    C.SetVariableInteger('counter', 2);
    Check(NodeValueToIntDef(G.EvaluatePinValue(V.FindPinByName('Value'), C)) = 2, 'Variable invalidates derived cache');
    var Source := AddProbe(G);
    var Sum := TAddExecNode.Create;
    Sum.SetupPins;
    Sum.FindValue('B').FloatValue := 1;
    G.AddNode(Sum);
    G.AddLink(TNodeLink.Create(Source.FindPinByName('Value'), Sum.FindPinByName('A')));
    C.SetOutputValue(Source.FindPinByName('Value'), MakeIntValue(3));
    Check(NodeValueToFloatDef(G.EvaluatePinValue(Sum.FindPinByName('Result'), C)) = 4, 'Initial derived expression');
    C.SetOutputValue(Source.FindPinByName('Value'), MakeIntValue(4));
    Check(NodeValueToFloatDef(G.EvaluatePinValue(Sum.FindPinByName('Result'), C)) = 5, 'Changed loop output invalidates expression');
  finally
    C.Free;
    G.Free;
  end;
end;

procedure TestWhileLoop;
begin
  var G := NewGraph;
  var C := TNodeExecutionContext.Create(G);
  try
    var Loop := TLoopNode.Create;
    Loop.SetupPins;
    G.AddNode(Loop);
    var Getter := TGetVariableNode.Create;
    Getter.SetupPins;
    Getter.FindValue('Name').StringValue := 'counter';
    G.AddNode(Getter);
    var Less := TLessNode.Create;
    Less.SetupPins;
    Less.FindValue('B').FloatValue := 3;
    G.AddNode(Less);
    var Add := TAddExecNode.Create;
    Add.SetupPins;
    Add.FindValue('B').FloatValue := 1;
    G.AddNode(Add);
    var Setter := TSetVariableNode.Create;
    Setter.SetupPins;
    Setter.FindValue('Name').StringValue := 'counter';
    G.AddNode(Setter);
    G.AddLink(TNodeLink.Create(Getter.FindPinByName('Value'), Less.FindPinByName('A')));
    G.AddLink(TNodeLink.Create(Less.FindPinByName('Result'), Loop.FindPinByName('Condition')));
    G.AddLink(TNodeLink.Create(Getter.FindPinByName('Value'), Add.FindPinByName('A')));
    G.AddLink(TNodeLink.Create(Add.FindPinByName('Result'), Setter.FindPinByName('Value')));
    G.AddLink(TNodeLink.Create(Loop.FindPinByName('Body'), Setter.GetExecInputPin));
    C.SetVariableInteger('counter', 0);
    Check(G.ExecuteFromNode(Loop, C), 'While execution succeeds');
    Check(C.GetVariableFloat('counter') = 3, 'While re-evaluates condition and body after variable changes');
  finally
    C.Free;
    G.Free;
  end;
end;

procedure PumpUntil(Condition: TFunc<Boolean>);
begin
  var Timer := TStopwatch.StartNew;
  while not Condition() do
  begin
    Check(Timer.ElapsedMilliseconds < 5000, 'Thread operation timed out');
    CheckSynchronize(10);
  end;
end;

procedure TestStepping(Mode: Integer);
begin
  var G := NewGraph;
  var D := TGraphDebugger.Create(G);
  var O := TObserver.Create;
  try
    var Loop := TForLoopNode.Create;
    Loop.SetupPins;
    Loop.FindPinByName('Start').DefaultValue := '0';
    Loop.FindPinByName('End').DefaultValue := '2';
    Loop.FindPinByName('Step').DefaultValue := '1';
    G.AddNode(Loop);
    var Body := AddProbe(G);
    var After := AddProbe(G);
    G.AddLink(TNodeLink.Create(Loop.FindPinByName('Body'), Body.GetExecInputPin));
    G.AddLink(TNodeLink.Create(Loop.FindPinByName('Exit'), After.GetExecInputPin));
    D.AddBreakpoint(Loop);
    O.Mode := Mode;
    O.Thread := TGraphExecutionThread.Create(G, Loop, D);
    try
      O.Thread.OnDebuggerPaused := O.Paused;
      O.Thread.Start;
      PumpUntil(function: Boolean begin Result := O.Pauses >= 2 end);
      if Mode = 1 then
        Check((O.LastPaused = Body) and (Body.Count = 0), 'StepInto pauses before loop body')
      else
        Check((O.LastPaused = After) and (Body.Count = 3), 'StepOver runs loop and pauses before successor');
      O.Thread.Continue;
      PumpUntil(function: Boolean begin Result := O.Thread.Finished end);
      Check((Body.Count = 3) and (After.Count = 1), 'Continue resumes exact execution frame');
    finally
      O.Thread.Free;
    end;
    // Stop a paused worker; queued events must not outlive its owner.
    O.Pauses := 0;
    O.Mode := 0;
    O.Thread := TGraphExecutionThread.Create(G, Loop, D);
    O.Thread.OnDebuggerPaused := O.Paused;
    O.Thread.Start;
    PumpUntil(function: Boolean begin Result := O.Pauses = 1 end);
    O.Thread.Free;
    CheckSynchronize;
  finally
    O.Free;
    D.Free;
    G.Free;
  end;
end;

procedure TestJSONImport;
begin
  var Editor := TNodeEditor.Create(nil);
  var Parser := TJsonNodeEditor.Create(Editor);
  try
    Parser.LoadFromString('{"items":[1,true,"text"],"empty":null}');
    var Before := Editor.SaveToJSONText;
    var Raised := False;
    try
      Parser.LoadFromString('{');
    except
      on E: EConvertError do Raised := True;
    end;
    Check(Raised and (Before = Editor.SaveToJSONText), 'Invalid JSON import preserves document');
    var JSON := TJSONValue.ParseJSONValue(Parser.SaveToString(False));
    try
      Check((JSON <> nil) and (JSON.GetValue<TJSONArray>('items').Count = 3), 'JSON import/export round trip');
    finally
      JSON.Free;
    end;
  finally
    Parser.Free;
    Editor.Free;
  end;
end;

function LargeJSON(Count: Integer): string;
begin
  var Text := TStringBuilder.Create;
  try
    Text.Append('[');
    for var I := 0 to Count - 1 do
    begin
      if I > 0 then
        Text.Append(',');
      Text.Append(I);
    end;
    Text.Append(']');
    Result := Text.ToString;
  finally
    Text.Free;
  end;
end;

procedure TestAsyncJSONImport;
begin
  var Editor := TNodeEditor.Create(nil);
  var Parser := TJsonNodeEditor.Create(Editor);
  var O := TObserver.Create;
  try
    Parser.LoadFromString('{"original":true}');
    var Before := Editor.SaveToJSONText;
    var OriginalGraph := Editor.Graph;
    Parser.OnImportFinished := O.Imported;
    var Text := LargeJSON(2000);
    var PulseDuringImport := False;
    TThread.ForceQueue(nil,
      procedure
      begin
        PulseDuringImport := Assigned(Parser) and Parser.IsLoading;
      end);
    var Timer := TStopwatch.StartNew;
    Parser.LoadFromStringAsync(Text);
    Check(Timer.ElapsedMilliseconds < 1000, 'Starting import must not build the graph on the UI thread');
    Check(Parser.IsLoading and (Before = Editor.SaveToJSONText), 'Document stays unchanged until publication');
    PumpUntil(function: Boolean begin Result := O.Imports = 1 end);
    Check(PulseDuringImport, 'UI event queue remains responsive during import');
    Check(O.ImportSuccess and O.ImportOnMainThread and (O.ImportError = ''), 'Successful completion on main thread');
    Check((Editor.Graph = OriginalGraph) and (Editor.Graph.Nodes.Count = 2001), 'Prepared graph published without replacing the graph object');
    Check(not Parser.IsLoading and (Parser.GetProgress = 1), 'Import reaches completed state');
    var Data := TJSONValue.ParseJSONValue(Parser.SaveToString(False)) as TJSONArray;
    try
      Check((Data.Count = 2000) and (TJSONNumber(Data.Items[1999]).AsDouble = 1999), 'Large import round trip');
    finally
      Data.Free;
    end;
  finally
    FreeAndNil(Parser);
    Editor.Free;
    O.Free;
  end;
end;

procedure TestAsyncJSONFailureAndFile;
begin
  var Editor := TNodeEditor.Create(nil);
  var Parser := TJsonNodeEditor.Create(Editor);
  var O := TObserver.Create;
  var FileName := TPath.GetTempFileName;
  try
    Parser.LoadFromString('{"original":true}');
    var Before := Editor.SaveToJSONText;
    Parser.OnImportFinished := O.Imported;
    Parser.LoadFromStringAsync('{');
    PumpUntil(function: Boolean begin Result := O.Imports = 1 end);
    Check(not O.ImportSuccess and O.ImportOnMainThread and (O.ImportError <> ''), 'Parse failure reported on main thread');
    Check(Before = Editor.SaveToJSONText, 'Async parse failure preserves document');
    Parser.LoadFromFileAsync(FileName + '.missing');
    PumpUntil(function: Boolean begin Result := O.Imports = 2 end);
    Check(not O.ImportSuccess and (O.ImportError <> ''), 'File read failure reported');
    Check(Before = Editor.SaveToJSONText, 'Async read failure preserves document');
    TFile.WriteAllText(FileName, '{"message":"Привет — JSON"}', TEncoding.UTF8);
    Parser.LoadFromFileAsync(FileName);
    PumpUntil(function: Boolean begin Result := O.Imports = 3 end);
    Check(O.ImportSuccess, 'Async file import succeeds');
    var Data := TJSONValue.ParseJSONValue(Parser.SaveToString(False));
    try
      Check(Data.GetValue<string>('message') = 'Привет — JSON', 'UTF-8 file contents preserved');
    finally
      Data.Free;
    end;
  finally
    Parser.Free;
    Editor.Free;
    O.Free;
    TFile.Delete(FileName);
  end;
end;

procedure TestAsyncJSONCancelAndSupersede;
begin
  var Editor := TNodeEditor.Create(nil);
  var Parser := TJsonNodeEditor.Create(Editor);
  var O := TObserver.Create;
  try
    Parser.LoadFromString('{"original":true}');
    var Before := Editor.SaveToJSONText;
    Parser.OnImportFinished := O.Imported;
    var Text := LargeJSON(3000);
    for var I := 1 to 20 do
    begin
      Parser.LoadFromStringAsync(Text);
      Parser.CancelImportAndWait;
    end;
    CheckSynchronize;
    Check(not Parser.IsLoading and (O.Imports = 0), 'Cancel-and-wait suppresses completion');
    Check(Before = Editor.SaveToJSONText, 'Cancelled import preserves document');
    // Cancel after the worker has prepared a result, but before its queued commit.
    Parser.LoadFromStringAsync('[1,2,3]');
    var Timer := TStopwatch.StartNew;
    while Parser.GetProgress < 0.97 do
    begin
      Check(Timer.ElapsedMilliseconds < 5000, 'Background preparation timed out');
      Sleep(1);
    end;
    Parser.CancelImport;
    PumpUntil(function: Boolean begin Result := O.Imports = 1 end);
    Check(not O.ImportSuccess and (O.ImportError = ''), 'Nonblocking cancellation reported without an error');
    Check(Before = Editor.SaveToJSONText, 'Queued result must not publish after cancellation');
    Parser.LoadFromStringAsync(Text);
    Parser.LoadFromStringAsync('{"latest":42}');
    PumpUntil(function: Boolean begin Result := O.Imports = 2 end);
    CheckSynchronize;
    Check(O.ImportSuccess and (O.Imports = 2), 'Only newest request completes');
    var Data := TJSONValue.ParseJSONValue(Parser.SaveToString(False));
    try
      Check(Data.GetValue<Double>('latest') = 42, 'Superseded import cannot overwrite newest document');
    finally
      Data.Free;
    end;
  finally
    Parser.Free;
    Editor.Free;
    O.Free;
  end;
end;

procedure TestAsyncJSONOwnerDestruction;
begin
  var O := TObserver.Create;
  try
    var Text := LargeJSON(3000);
    for var I := 0 to 2 do
    begin
      var Editor := TNodeEditor.Create(nil);
      try
        var Parser := TJsonNodeEditor.Create(Editor);
        Parser.OnImportFinished := O.Imported;
        Parser.LoadFromStringAsync(Text);
        if I = 1 then
        begin
          var Timer := TStopwatch.StartNew;
          while Parser.GetProgress < 0.15 do
          begin
            Check(Timer.ElapsedMilliseconds < 5000, 'Background build timed out');
            Sleep(1);
          end;
        end;
        if I = 2 then
        begin
          // A finished worker can still have an unprocessed UI callback.
          Parser.CancelImportAndWait;
          Parser.LoadFromStringAsync('[1]');
          var Timer := TStopwatch.StartNew;
          while Parser.GetProgress < 0.97 do
          begin
            Check(Timer.ElapsedMilliseconds < 5000, 'Result preparation timed out');
            Sleep(1);
          end;
        end;
      finally
        Editor.Free;
      end;
      CheckSynchronize;
      Check(O.Imports = 0, 'Owner destruction cancels work and removes queued callbacks');
    end;
  finally
    O.Free;
  end;
end;

procedure TestAsyncJSONFormClose;
begin
  var FileName := TPath.GetTempFileName;
  try
    TFile.WriteAllText(FileName, LargeJSON(3000), TEncoding.UTF8);
    for var I := 0 to 4 do
    begin
      var Form := TFormMain.Create(nil);
      try
        Form.ImportJSONFile(FileName);
        Check(FrameProgress <> nil, 'Import progress is displayed');
        if I in [1, 4] then
        begin
          // Cancel closes the inline dialog using the UI library's queued Free.
          var Parent := FrameProgress.Parent;
          while (Parent <> nil) and not (Parent is TFrameInnerDialog) do
            Parent := Parent.Parent;
          Check(Parent <> nil, 'Import dialog exists');
          TFrameInnerDialog(Parent).FrameDialog.ModalResult := mrCancel;
          if I = 4 then
          begin
            CheckSynchronize;
            Check(FrameProgress = nil, 'Cancelled dialog releases progress while form stays alive');
          end;
        end;
        if I = 2 then
        begin
          var CanClose := True;
          Form.FormCloseQuery(Form, CanClose);
          Check(CanClose, 'Closing a form cancels the import');
        end;
        if I = 3 then
          PumpUntil(function: Boolean begin Result := FrameProgress = nil end);
      finally
        Form.Free;
      end;
      CheckSynchronize;
      Check(FrameProgress = nil, 'Closing form releases progress and pending dialog callbacks');
    end;
  finally
    TFile.Delete(FileName);
  end;
end;

procedure TestEditorLifecycle;
begin
  var Editor := TNodeEditor.Create(nil);
  var O := TObserver.Create;
  try
    Editor.Graph.Registry.RegisterNode('probe', 'Probe', TProbeNode);
    var N := AddProbe(Editor.Graph);
    Editor.OnExecutionFinished := O.Completed;
    for var I := 1 to 3 do
    begin
      Check(Editor.ExecuteGraph(N), 'Start editor execution');
      PumpUntil(function: Boolean begin Result := O.Completions = I end);
      Check(not Editor.IsExecutionRunning, 'Completed editor is stopped');
      Check(Editor.ExecutionContext <> nil, 'Completed context remains available');
    end;
    var Wait := TWaitNode.Create;
    Wait.SetupPins;
    Wait.FindValue('Duration').FloatValue := 30000;
    Editor.Graph.AddNode(Wait);
    Editor.ExecuteGraph(Wait);
    PumpUntil(function: Boolean begin Result := Editor.IsExecutionRunning end);
    var Timer := TStopwatch.StartNew;
    Editor.Controller.AddNode(Editor.Graph.Registry.CreateNode('probe', TPointF.Zero));
    Check(Timer.ElapsedMilliseconds < 1000, 'Graph editing cancels waiting worker promptly');
    Check(not Editor.IsExecutionRunning, 'Editing stops execution');
    Editor.ToggleBreakpoint(N);
    Editor.ExecuteGraph(N);
    PumpUntil(function: Boolean begin Result := Editor.IsExecutionPaused end);
    FreeAndNil(Editor);
    CheckSynchronize;
    // A nil start still reports completion, and a never-started thread can be freed.
    var G := NewGraph;
    try
      var Thread := TGraphExecutionThread.Create(G, nil);
      Thread.OnFinished := O.Completed;
      try
        Thread.Start;
        PumpUntil(function: Boolean begin Result := Thread.Finished end);
        CheckSynchronize;
        Check(O.Completions = 4, 'Nil-start completion notification');
      finally
        Thread.Free;
      end;
      Thread := TGraphExecutionThread.Create(G, nil);
      Thread.Free;
    finally
      G.Free;
    end;
  finally
    Editor.Free;
    O.Free;
  end;
end;

procedure TestCreateCompatibleNode;
begin
  var G := NewGraph;
  var C := TNodeEditorController.Create(G);
  try
    RegisterCompatibilityNodes(G);
    var SourceNode := AddProbe(G);
    var Source := SourceNode.FindPinByName('Value');
    Source.PinType.TypeId := TNodeValueKind.Float;
    Source.AllowMultipleConnections := False;
    var Before := G.CaptureJSONText;
    for var Invalid in ['compat_in_string', 'compat_out_float', 'compat_in_exec',
      'compat_in_busy', 'compat_in_pin_hidden', 'compat_definition_hidden', 'missing'] do
      Check(C.CreateNodeForLinkPin(Invalid, Source.Id, TPointF.Zero) = nil, 'Reject invalid creation: ' + Invalid);
    Check(C.CreateNodeForLinkPin('compat_in_float', 'deleted-pin', TPointF.Zero) = nil, 'Deleted source is rejected');
    Check(C.CreateNodeForLinkPin('compat_in_float', Source.Id, TPointF.Zero, 'missing-pin') = nil, 'Named target must exist');
    Check((Before = G.CaptureJSONText) and (G.UndoStack.Count = 0), 'Rejected candidates leave no orphan nodes or undo entries');
    var Created := C.CreateNodeForLinkPin('compat_in_float', Source.Id, PointF(400, 200));
    Check((Created <> nil) and (G.Links.Count = 1), 'Create and connect to an input');
    Check((G.Links[0].FromPin = Source) and (G.Links[0].ToPin.OwnerNode = Created), 'Forward link orientation');
    Check(C.CreateNodeForLinkPin('compat_in_int', Source.Id, TPointF.Zero) = nil, 'Source output capacity is rechecked before adding a node');
    Check(G.Nodes.Count = 2, 'Occupied source leaves no orphan node');
    var SourceInput := SourceNode.FindPinByName('In');
    Created := C.CreateNodeForLinkPin('compat_out_int', SourceInput.Id, PointF(400, 200));
    Check((Created <> nil) and (G.Links.Count = 2), 'Create and connect from an output');
    Check((G.Links[1].ToPin = SourceInput) and (G.Links[1].FromPin.OwnerNode = Created), 'Reverse link orientation');
    var DeletedId := SourceInput.Id;
    G.RemoveNode(SourceNode);
    var Count := G.Nodes.Count;
    Check(C.CreateNodeForLinkPin('compat_out_int', DeletedId, TPointF.Zero) = nil, 'Source removal after opening search is safe');
    Check(G.Nodes.Count = Count, 'Removed source leaves no orphan node');
  finally
    C.Free;
    G.Free;
  end;
end;

procedure TestCompatibleSearch;
begin
  var G := NewGraph;
  var Form: TFormNodeEditorSearch := nil;
  try
    RegisterCompatibilityNodes(G);
    var SourceNode := AddProbe(G);
    var Source := SourceNode.FindPinByName('Value');
    Source.PinType.TypeId := TNodeValueKind.Float;
    Source.AllowMultipleConnections := False;
    Form := TFormNodeEditorSearch.CreateSearch(nil, G.Registry);
    Check(SearchHasType(Form, 'compat_out_string'), 'Ordinary Add keeps the complete library');
    Check(not SearchHasType(Form, 'compat_definition_hidden'), 'Hidden definitions stay out of the library');
    Form.FilterForPin(G, Source);
    Check(SearchHasType(Form, 'compat_in_int') and not SearchHasType(Form, 'compat_out_float'), 'Search uses direction and numeric compatibility');
    Check((Form.ListBoxItems.Selected <> nil) and not Form.ListBoxItems.Selected.TagString.IsEmpty, 'Initial selection is a node, not a category');
    Form.SearchBoxFilter.Text := 'compat_in_string';
    Check(Form.ListBoxItems.Count = 0, 'Text filter cannot reveal incompatible nodes or empty headers');
    Form.SearchBoxFilter.Text := 'Pin compatibility';
    Check(SearchHasType(Form, 'compat_in_float'), 'Description search is not overridden by caption-only filtering');
    Form.SearchBoxFilter.Text := 'compat_in_float';
    Check(SearchHasType(Form, 'compat_in_float') and not SearchHasType(Form, 'compat_in_int'), 'Text filter intersects compatibility');
    var Callbacks := 0;
    Form.OnSelectNode := procedure(NodeType: string) begin Inc(Callbacks) end;
    var Target := G.Registry.CreateNode('compat_in_float', TPointF.Zero);
    G.AddNode(Target);
    G.AddLink(TNodeLink.Create(Source, Target.GetInput(0)));
    Form.ListBoxItemsDblClick(nil);
    Check((Callbacks = 0) and (Form.SelectedNodeType = '') and (Form.ListBoxItems.Count = 0), 'Search revalidates source capacity when selecting');
    G.RemoveLink(G.Links[0]);
    Form.SearchBoxFilter.Text := '';
    Form.FilterForPin(G, Source);
    G.RemoveNode(SourceNode);
    Form.ListBoxItemsDblClick(nil);
    Check((Callbacks = 0) and (Form.ListBoxItems.Count = 0), 'Search handles a deleted source without stale pin references');
    Form.FilterValue(TPinDirection.Input, TNodeValueKind.Float);
    Check(SearchHasType(Form, 'compat_in_float') and not SearchHasType(Form, 'compat_out_float'), 'Legacy filter honors requested candidate direction');
    Form.FilterForPin(G, nil);
    Check(Form.ListBoxItems.Count = 0, 'Missing source produces an empty filtered library');
  finally
    Form.Free;
    G.Free;
  end;
end;

procedure Run(const Name: string; Test: TProc);
begin
  try
    Test();
    Writeln('PASS ', Name);
  except
    on E: Exception do
    begin
      Inc(Failures);
      Writeln('FAIL ', Name, ': ', E.ClassName, ': ', E.Message);
    end;
  end;
end;

begin
  Application.Initialize;
  Run('link removal and replacement', TestRemove);
  Run('replacement undo and redo', TestUndoReplacement);
  Run('reconnect topology and rejection', TestReconnect);
  Run('dynamic pin removal and transaction rollback', TestRemovePinAndCancel);
  Run('failed load preserves document', TestFailedLoad);
  Run('GitHub graph load and round trip', TestGitHubGraph);
  Run('collapsed height round trip', TestCollapsedHeight);
  Run('runtime cache invalidation', TestRuntimeCache);
  Run('while condition and variable updates', TestWhileLoop);
  Run('breakpoint, StepInto, Continue, Stop', procedure begin TestStepping(1) end);
  Run('breakpoint, StepOver, Continue, Stop', procedure begin TestStepping(2) end);
  Run('JSON import and rejection', TestJSONImport);
  Run('compatible node types, kinds, directions, pin capacity', TestCompatibleNodeTypes);
  Run('compatible creation and stale source validation', TestCreateCompatibleNode);
  Run('compatible search, text filter, selection revalidation', TestCompatibleSearch);
  Run('async JSON, UI responsiveness, atomic publication', TestAsyncJSONImport);
  Run('async JSON failures and UTF-8 file', TestAsyncJSONFailureAndFile);
  Run('async JSON cancellation and superseded requests', TestAsyncJSONCancelAndSupersede);
  Run('async JSON owner destruction and queued publication', TestAsyncJSONOwnerDestruction);
  Run('async JSON form close and queued progress dialog destruction', TestAsyncJSONFormClose);
  Run('editor restart, edit, paused destruction, nil start', TestEditorLifecycle);
  if Failures <> 0 then
    ExitCode := 1;
end.
