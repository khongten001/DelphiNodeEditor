unit FMX.NodeEditor.Node.HTTP;

interface

uses
  System.Classes, FMX.NodeEditor.Node, System.SysUtils, System.Types,
  System.UITypes, FMX.Graphics, FMX.NodeEditor.Types,
  FMX.NodeEditor.Executor.Runtime, FMX.NodeEditor.Graph, System.Net.HttpClient;

type
  THTTPValueNode = class abstract(TExecutableNode)
  protected
    FUrl: TNodePin;
    FBody: TNodePin;
    FMethod: TNodePin;
    FResponse: TNodePin;
    FResponseCode: TNodePin;
    FClient: THTTPClient;
  public
    constructor Create; override;
    destructor Destroy; override;
    procedure SetupPins; override;
  end;

  THTTPStringNode = class(THTTPValueNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  public
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

  THTTPBitmapNode = class(THTTPValueNode)
  public
    constructor Create; override;
    procedure SetupPins; override;
  public
    procedure Execute(AContext: TNodeExecutionContext); override;
  end;

procedure RegisterHTTPNodes(ARegistry: TNodeRegistry);

implementation

uses
  System.Math, FMX.Types;

procedure RegisterHTTPNodes(ARegistry: TNodeRegistry);
begin
  if ARegistry = nil then
    Exit;

  ARegistry.RegisterNodeEx('http_node_string', 'HTTP Request string', 'HTTP', 'HTTP Request string',
    'http,get,post,https,string', '', THTTPStringNode, TAlphaColors.Null);

  ARegistry.RegisterNodeEx('http_node_bitmap', 'HTTP Request bitmap', 'HTTP', 'HTTP Request bitmap',
    'http,get,post,https,bitmap', '', THTTPBitmapNode, TAlphaColors.Null);
end;

{ THTTPValueNode }

constructor THTTPValueNode.Create;
begin
  inherited;
  Width := 200;
  Height := 200;
  HeaderColor := $FF737373;

  FClient := THTTPClient.Create;
end;

procedure THTTPValueNode.SetupPins;
begin
  ClearPins;
  AddExecPins;

  FUrl := AddInputPinAndValue('Url', TNodeValueKind.string, False, TPinKind.Data, '');
  FMethod := AddInputPinAndValue('Method', TNodeValueKind.string, False, TPinKind.Data, 'GET');
  FBody := AddInputPinAndValue('Body', TNodeValueKind.string, False, TPinKind.Data, '');
end;

destructor THTTPValueNode.Destroy;
begin
  FClient.Free;
  inherited;
end;

{ THTTPStringNode }

constructor THTTPStringNode.Create;
begin
  inherited;
  NodeType := 'http_node_string';
end;

procedure THTTPStringNode.Execute(AContext: TNodeExecutionContext);
begin
  var Method := AContext.GetInputValueOrVar(FMethod).AsString;
  var Url := AContext.GetInputValueOrVar(FUrl).AsString;
  var Body := AContext.GetInputValueOrVar(FBody).AsString;

  var Stream: TStream := nil;
  if not Body.IsEmpty then
    Stream := TStringStream.Create(Body);
  try
    var Request := FClient.GetRequest(Method, Url);
    var Response := FClient.Execute(Request, Stream);

    AContext.SetOutputValue(FResponse, Response.ContentAsString);
    AContext.SetOutputValue(FResponseCode, Response.StatusCode);
  finally
    Stream.Free;
  end;
  AContext.SelectExecOutput(FExecOut);
end;

procedure THTTPStringNode.SetupPins;
begin
  inherited;

  FResponse := AddOutputPin('Response', TNodeValueKind.string, False, TPinKind.Data);
  FResponseCode := AddOutputPin('Status', TNodeValueKind.Integer, False, TPinKind.Data);
end;

{ THTTPBitmapNode }

constructor THTTPBitmapNode.Create;
begin
  inherited;
  NodeType := 'http_node_bitmap';
end;

procedure THTTPBitmapNode.Execute(AContext: TNodeExecutionContext);
begin
  inherited;
  var Method := AContext.GetInputValueOrVar(FMethod).AsString;
  var Url := AContext.GetInputValueOrVar(FUrl).AsString;
  var Body := AContext.GetInputValueOrVar(FBody).AsString;

  var Stream: TStream := nil;
  if not Body.IsEmpty then
    Stream := TStringStream.Create(Body);
  try
    var Request := FClient.GetRequest(Method, Url);
    var Response := FClient.Execute(Request, Stream);

    var BitmapObj: IBitmapNodeObject := TBitmapObject.CreateBitmap;
    try
      BitmapObj.GetBitmap.LoadFromStream(Response.ContentStream);
    except
      BitmapObj.SetBitmap(nil);
    end;

    AContext.SetOutputValue(FResponse, MakeBitmapValue(BitmapObj));
    AContext.SetOutputValue(FResponseCode, Response.StatusCode);
  finally
    Stream.Free;
  end;
  AContext.SelectExecOutput(FExecOut);
end;

procedure THTTPBitmapNode.SetupPins;
begin
  inherited;

  FResponse := AddOutputPin('Response', TNodeValueKind.Bitmap, False, TPinKind.Data);
  FResponseCode := AddOutputPin('Status', TNodeValueKind.Integer, False, TPinKind.Data);
end;

end.

