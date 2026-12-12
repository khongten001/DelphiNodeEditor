unit FMX.NodeEditor.Node.JSON;

interface

uses
  FMX.NodeEditor.Node, System.SysUtils, System.UITypes, System.JSON,
  FMX.NodeEditor.Types, FMX.NodeEditor.Executor.Runtime, FMX.NodeEditor.Graph;

const
  JSONNodeIconPath = 'M5 3h2v2H5v5a2 2 0 0 1-2 2a2 2 0 0 1 2 2v5h2v2H5c-1.07-.27-2-.9-2-2v-4a2 2 0 0 0-2-2H0v-2h1a2 2 0 0 0 2-2V5a2 2 0 0 1 2-2m14 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2a2 2 0 0 1-2-2V5h-2V3zm-7 12a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m-4 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1m8 0a1 1 0 0 1 1 1a1 1 0 0 1-1 1a1 1 0 0 1-1-1a1 1 0 0 1 1-1';

type
  TJSONValueNode = class(TExecutableNode)
  protected
    FInput, FOutput: TNodePin;
  public
    procedure RebindPins; override;
    constructor Create; override;
    procedure SetupPins; override;
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

  TJSONFieldsNode = class(TExecutableNode)
  private
    FInput: TNodePin;
  public
    constructor Create; override;
    procedure SetupPins; override;
    procedure RebindPins; override;
    function DescribeConfiguredOutputPins(out Specs: TArray<TDynamicPinSpec>): Boolean; override;
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

  TJSONPathNode = class abstract(TExecutableNode)
  protected
    FInput, FPath, FOutput: TNodePin;
    function ValueKind: TNodeValueKind; virtual; abstract;
    function Accepts(AValue: TJSONValue): Boolean; virtual;
  public
    procedure RebindPins; override;
    constructor Create; override;
    procedure SetupPins; override;
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

  TJSONStringValueNode = class(TJSONPathNode)
  protected
    function ValueKind: TNodeValueKind; override;
  public
    constructor Create; override;
  end;
  TJSONNumberValueNode = class(TJSONPathNode)
  protected
    function ValueKind: TNodeValueKind; override;
  public
    constructor Create; override;
  end;
  TJSONBooleanValueNode = class(TJSONPathNode)
  protected
    function ValueKind: TNodeValueKind; override;
  public
    constructor Create; override;
  end;
  TJSONObjectValueNode = class(TJSONPathNode)
  protected
    function ValueKind: TNodeValueKind; override;
    function Accepts(AValue: TJSONValue): Boolean; override;
  public
    constructor Create; override;
  end;
  TJSONArrayValueNode = class(TJSONPathNode)
  protected
    function ValueKind: TNodeValueKind; override;
    function Accepts(AValue: TJSONValue): Boolean; override;
  public
    constructor Create; override;
  end;

  TJSONNullValueNode = class(TJSONPathNode)
  protected
    function ValueKind: TNodeValueKind; override;
    function Accepts(AValue: TJSONValue): Boolean; override;
  public
    constructor Create; override;
  end;

// A single-value XPath subset: /property/nested, /items[1]/name, /[1].
// Array indices are one-based; empty path, / and . select the root.
// Predicates, wildcards, attributes and recursive descent are not supported.
function FindJSONXPath(ARoot: TJSONValue; const APath: string): TJSONValue;
procedure RegisterJSONValueNodes(ARegistry: TNodeRegistry);

implementation

uses
  System.Rtti, System.TypInfo, System.Generics.Collections;

function FindJSONXPath(ARoot: TJSONValue; const APath: string): TJSONValue;
begin
  Result := ARoot;
  var Path := APath.Trim;
  if (Path = '') or (Path = '/') or (Path = '.') then
    Exit;
  if Path.StartsWith('/') then
    Delete(Path, 1, 1);
  // A JSON-quoted single member selector preserves arbitrary imported keys.
  if Path.StartsWith('["') and Path.EndsWith(']') then
  begin
    var Selector := TJSONValue.ParseJSONValue(Path);
    try
      if not (Selector is TJSONArray) or (TJSONArray(Selector).Count <> 1) then
        raise ENodeExecutionError.CreateFmt('Invalid JSON member selector "%s"', [APath]);
      if not (TJSONArray(Selector).Items[0] is TJSONString) then
        raise ENodeExecutionError.CreateFmt('Invalid JSON member selector "%s"', [APath]);
      if not (Result is TJSONObject) then
        Exit(nil);
      var Pair := TJSONObject(Result).Get(TJSONArray(Selector).Items[0].Value);
      if Pair = nil then
        Exit(nil);
      Exit(Pair.JsonValue);
    finally
      Selector.Free;
    end;
  end;
  for var Segment in Path.Split(['/']) do
  begin
    if Segment.IsEmpty then
      raise ENodeExecutionError.CreateFmt('Invalid JSON XPath "%s": empty segment', [APath]);
    var Bracket := Segment.IndexOf('[');
    var Name := if Bracket < 0 then Segment else Segment.Substring(0, Bracket);
    if not Name.IsEmpty then
    begin
      if not (Result is TJSONObject) then
        Exit(nil);
      // Direct lookup preserves property names containing dots.
      var Pair := TJSONObject(Result).Get(Name);
      if Pair = nil then
        Exit(nil);
      Result := Pair.JsonValue;
    end;
    if Bracket < 0 then
      Continue;
    var Pos := Bracket;
    while Pos < Segment.Length do
    begin
      if Segment[Pos + 1] <> '[' then
        raise ENodeExecutionError.CreateFmt('Invalid JSON XPath "%s"', [APath]);
      var Closing := Segment.IndexOf(']', Pos + 1);
      if Closing < 0 then
        raise ENodeExecutionError.CreateFmt('Invalid JSON XPath "%s": missing ]', [APath]);
      var Text := Segment.Substring(Pos + 1, Closing - Pos - 1);
      for var Ch in Text do
        if not CharInSet(Ch, ['0'..'9']) then
          raise ENodeExecutionError.CreateFmt('Invalid JSON XPath "%s": expected a one-based array index', [APath]);
      var Index: Integer;
      if not TryStrToInt(Text, Index) or (Index < 1) then
        raise ENodeExecutionError.CreateFmt('Invalid JSON XPath "%s": expected a one-based array index', [APath]);
      if not (Result is TJSONArray) then
        Exit(nil);
      if Index > TJSONArray(Result).Count then
        Exit(nil);
      Result := TJSONArray(Result).Items[Index - 1];
      Pos := Closing + 1;
    end;
  end;
end;

function ParseInput(AContext: TNodeExecutionContext; APin: TNodePin): TJSONValue;
begin
  var Input := AContext.GetInputValueOrVar(APin);
  if not (Input.Kind in [tkString, tkLString, tkWString, tkUString]) then
    raise ENodeExecutionError.Create('JSON input must contain JSON text');
  var Text := Input.AsString;
  Result := TJSONValue.ParseJSONValue(Text, False, True);
  if Result = nil then
    raise ENodeExecutionError.Create('JSON input is empty or invalid');
end;

constructor TJSONValueNode.Create;
begin
  inherited;
  NodeType := 'json_value';
  Width := 220;
  Height := 0;
  HeaderColor := $FFD8D8D8;
  BodyColor := $FFFFFFFF;
  IconPath := JSONNodeIconPath;
end;

procedure TJSONValueNode.SetupPins;
begin
  ClearPins;
  AddExecPins;
  // Accept JSON or text sources such as HTTP responses; reject unrelated types.
  // ParseInput validates the runtime payload before publishing the JSON output.
  FInput := AddInputPinAndValue('JSON', TNodeValueKind.JSON, False, TPinKind.Data, '{}');
  Include(FInput.PinType.Flags, TPinTypeFlag.AcceptsString);
  FOutput := AddOutputPin('Value', TNodeValueKind.JSON, False, TPinKind.Data);
  FOutput.AllowMultipleConnections := True;
  Height := 0;
end;

procedure TJSONValueNode.Execute(AContext: TNodeExecutionContext);
begin
  var JSON := ParseInput(AContext, FInput);
  try
    // Transfer text, never a borrowed TJSONValue pointer, through the runtime.
    AContext.SetOutputValue(FOutput, MakeStringValue(JSON.ToJSON));
  finally
    JSON.Free;
  end;
  AContext.SelectExecOutput(FExecOut);
end;

constructor TJSONFieldsNode.Create;
begin
  inherited;
  NodeType := 'json_fields';
  Width := 240;
  Height := 0;
  HeaderColor := $FF8C5700;
  IconPath := JSONNodeIconPath;
end;

procedure TJSONFieldsNode.SetupPins;
begin
  ClearPins;
  AddExecPins;
  FInput := AddInputPinAndValue('JSON', TNodeValueKind.JSON, False, TPinKind.Data, '{}');
  Include(FInput.PinType.Flags, TPinTypeFlag.AcceptsString);
  Height := 0;
end;

procedure TJSONFieldsNode.RebindPins;
begin
  inherited;
  FInput := FindPinBySignature('JSON', TPinDirection.Input, TPinKind.Data);
end;

function JSONFieldKind(AValue: TJSONValue): TNodeValueKind;
begin
  if AValue is TJSONString then
    Exit(TNodeValueKind.String);
  if AValue is TJSONNumber then
    Exit(TNodeValueKind.Float);
  if AValue is TJSONBool then
    Exit(TNodeValueKind.Boolean);
  // Objects, arrays and null are passed as serialized JSON.
  Result := TNodeValueKind.JSON;
end;

function JSONFieldValue(AValue: TJSONValue): TValue;
begin
  case JSONFieldKind(AValue) of
    TNodeValueKind.String: Result := MakeStringValue(AValue.Value);
    TNodeValueKind.Float: Result := MakeFloatValue(TJSONNumber(AValue).AsDouble);
    TNodeValueKind.Boolean: Result := MakeBoolValue(TJSONBool(AValue).AsBoolean);
  else
    Result := MakeStringValue(AValue.ToJSON);
  end;
end;

function TJSONFieldsNode.DescribeConfiguredOutputPins(out Specs: TArray<TDynamicPinSpec>): Boolean;
begin
  Specs := nil;
  Result := False;
  var Configured := FindValue('JSON');
  if Configured = nil then
    Exit;
  var JSON := TJSONValue.ParseJSONValue(Configured.JSONValue);
  try
    if not (JSON is TJSONObject) then
      Exit;
    var Names := TDictionary<string, Byte>.Create;
    try
      var Fields := TJSONObject(JSON);
      SetLength(Specs, Fields.Count);
      for var I := 0 to Fields.Count - 1 do
      begin
        var Pair := Fields.Pairs[I];
        var Name := Pair.JsonString.Value;
        if not Names.TryAdd(Name, 0) then
        begin
          Specs := nil;
          Exit;
        end;
        Specs[I] := TDynamicPinSpec.Create(Name, JSONFieldKind(Pair.JsonValue));
      end;
      Result := True;
    finally
      Names.Free;
    end;
  finally
    JSON.Free;
  end;
end;

procedure TJSONFieldsNode.Execute(AContext: TNodeExecutionContext);
begin
  var JSON := ParseInput(AContext, FInput);
  try
    if not (JSON is TJSONObject) then
      raise ENodeExecutionError.Create('JSON Fields expects a JSON object');

    var Fields := TDictionary<string, TJSONValue>.Create;
    try
      for var Pair in TJSONObject(JSON) do
      begin
        var Name := Pair.JsonString.Value;
        if not Fields.TryAdd(Name, Pair.JsonValue) then
          raise ENodeExecutionError.CreateFmt('Duplicate JSON field "%s"', [Name]);
      end;

      AContext.InvalidateComputedValues;
      for var Pin in FOutputs do
        if Pin.SchemaManaged then
        begin
          var Value: TJSONValue;
          if Fields.TryGetValue(Pin.Name, Value) and (Pin.PinType.TypeId = JSONFieldKind(Value)) then
            AContext.SetPinValue(Pin, JSONFieldValue(Value))
          else
            AContext.SetPinValue(Pin, TValue.Empty);
        end;
    finally
      Fields.Free;
    end;
  finally
    JSON.Free;
  end;
  AContext.SelectExecOutput(FExecOut);
end;

constructor TJSONPathNode.Create;
begin
  inherited;
  Width := 240;
  Height := 0;
  HeaderColor := $FFD8D8D8;
  BodyColor := $FFFFFFFF;
  IconPath := JSONNodeIconPath;
end;

procedure TJSONPathNode.SetupPins;
begin
  ClearPins;
  AddExecPins;
  FInput := AddInputPin('JSON', TNodeValueKind.JSON, False, TPinKind.Data);
  FPath := AddInputPinAndValue('XPath', TNodeValueKind.String, False, TPinKind.Data, '/');
  FOutput := AddOutputPin('Value', ValueKind, False, TPinKind.Data);
  FOutput.AllowMultipleConnections := True;
  Height := 0;
end;

function TJSONPathNode.Accepts(AValue: TJSONValue): Boolean;
begin
  case ValueKind of
    TNodeValueKind.String: Result := AValue is TJSONString;
    TNodeValueKind.Float: Result := AValue is TJSONNumber;
    TNodeValueKind.Boolean: Result := AValue is TJSONBool;
  else
    Result := False;
  end;
end;

procedure TJSONPathNode.Execute(AContext: TNodeExecutionContext);
begin
  var JSON := ParseInput(AContext, FInput);
  try
    var Path := NodeValueToStringDef(AContext.GetInputValueOrVar(FPath), '/');
    var Value := FindJSONXPath(JSON, Path);
    if Value = nil then
      raise ENodeExecutionError.CreateFmt('JSON XPath "%s" was not found', [Path]);
    if not Accepts(Value) then
      raise ENodeExecutionError.CreateFmt('JSON XPath "%s": value does not match node type %s', [Path, NodeType]);
    case ValueKind of
      TNodeValueKind.String: AContext.SetOutputValue(FOutput, MakeStringValue(Value.Value));
      TNodeValueKind.Float: AContext.SetOutputValue(FOutput, MakeFloatValue(TJSONNumber(Value).AsDouble));
      TNodeValueKind.Boolean: AContext.SetOutputValue(FOutput, MakeBoolValue(TJSONBool(Value).AsBoolean));
      TNodeValueKind.JSON: AContext.SetOutputValue(FOutput, MakeStringValue(Value.ToJSON));
    end;
  finally
    JSON.Free;
  end;
  AContext.SelectExecOutput(FExecOut);
end;

constructor TJSONStringValueNode.Create;
begin
  inherited;
  NodeType := 'json_value_string';
  HeaderColor := $FF0046AE;
end;
function TJSONStringValueNode.ValueKind: TNodeValueKind;
begin
  Result := TNodeValueKind.String;
end;
constructor TJSONNumberValueNode.Create;
begin
  inherited;
  NodeType := 'json_value_number';
  HeaderColor := $FF9D0068;
end;
function TJSONNumberValueNode.ValueKind: TNodeValueKind;
begin
  Result := TNodeValueKind.Float;
end;
constructor TJSONBooleanValueNode.Create;
begin
  inherited;
  NodeType := 'json_value_boolean';
  HeaderColor := $FFA63C00;
end;
function TJSONBooleanValueNode.ValueKind: TNodeValueKind;
begin
  Result := TNodeValueKind.Boolean;
end;
constructor TJSONObjectValueNode.Create;
begin
  inherited;
  NodeType := 'json_value_object';
  HeaderColor := $FF8C5700;
end;
function TJSONObjectValueNode.ValueKind: TNodeValueKind;
begin
  Result := TNodeValueKind.JSON;
end;
function TJSONObjectValueNode.Accepts(AValue: TJSONValue): Boolean;
begin
  Result := AValue is TJSONObject;
end;
constructor TJSONArrayValueNode.Create;
begin
  inherited;
  NodeType := 'json_value_array';
  HeaderColor := $FF830D0D;
end;
function TJSONArrayValueNode.ValueKind: TNodeValueKind;
begin
  Result := TNodeValueKind.JSON;
end;
function TJSONArrayValueNode.Accepts(AValue: TJSONValue): Boolean;
begin
  Result := AValue is TJSONArray;
end;

constructor TJSONNullValueNode.Create;
begin
  inherited;
  NodeType := 'json_value_null';
  HeaderColor := $FF4F4F4F;
end;

function TJSONNullValueNode.ValueKind: TNodeValueKind;
begin
  Result := TNodeValueKind.JSON;
end;

function TJSONNullValueNode.Accepts(AValue: TJSONValue): Boolean;
begin
  Result := AValue is TJSONNull;
end;

procedure RegisterJSONValueNodes(ARegistry: TNodeRegistry);
begin
  if ARegistry = nil then
    Exit;
  ARegistry.RegisterNodeEx('json_value', 'JSON Value', 'JSON Values',
    'Store or read a JSON document.', 'json,document,value', '', TJSONValueNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_fields', 'JSON Fields', 'JSON Values',
    'Apply a JSON object in the inspector to configure typed outputs for its fields.',
    'json,object,fields,split,unpack', '', TJSONFieldsNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_value_string', 'JSON String Value', 'JSON Values',
    'Read a string using XPath, e.g. /items[1]/name.', 'json,xpath,string', '', TJSONStringValueNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_value_number', 'JSON Number Value', 'JSON Values',
    'Read a number using XPath.', 'json,xpath,float,number', '', TJSONNumberValueNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_value_boolean', 'JSON Boolean Value', 'JSON Values',
    'Read a boolean using XPath.', 'json,xpath,boolean', '', TJSONBooleanValueNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_value_object', 'JSON Object Value', 'JSON Values',
    'Read an object as JSON using XPath.', 'json,xpath,object', '', TJSONObjectValueNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_value_null', 'JSON Null Value', 'JSON Values',
    'Read null as JSON using XPath.', 'json,xpath,null', '', TJSONNullValueNode, TAlphaColors.Null);
  ARegistry.RegisterNodeEx('json_value_array', 'JSON Array Value', 'JSON Values',
    'Read an array as JSON using XPath.', 'json,xpath,array', '', TJSONArrayValueNode, TAlphaColors.Null);
end;

procedure TJSONValueNode.RebindPins;
begin
  inherited;
  FInput := FindPinBySignature('JSON', TPinDirection.Input, TPinKind.Data);
  if FInput <> nil then
  begin
    // Older graphs serialized this input as Any; restore its actual contract.
    FInput.SetTypeId(False, TNodeValueKind.JSON);
    Include(FInput.PinType.Flags, TPinTypeFlag.AcceptsString);
  end;
  FOutput := FindPinBySignature('Value', TPinDirection.Output, TPinKind.Data);
end;

procedure TJSONPathNode.RebindPins;
begin
  inherited;
  FInput := FindPinBySignature('JSON', TPinDirection.Input, TPinKind.Data);
  FPath := FindPinBySignature('XPath', TPinDirection.Input, TPinKind.Data);
  FOutput := FindPinBySignature('Value', TPinDirection.Output, TPinKind.Data);
end;

end.
