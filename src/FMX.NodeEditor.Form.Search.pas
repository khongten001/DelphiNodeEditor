unit FMX.NodeEditor.Form.Search;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.ListBox, FMX.NodeEditor.Node, System.Actions, FMX.ActnList,
  FMX.Controls.Presentation, FMX.Edit, FMX.SearchBox, FMX.NodeEditor.Graph,
  FMX.NodeEditor.Types, WinUI3.Form, FMX.StdCtrls;

type
  TFormNodeEditorSearch = class(TWinUIForm)
    ListBoxItems: TListBox;
    ActionList: TActionList;
    ActionEsc: TAction;
    SearchBoxFilter: TSearchBox;
    Layout28: TLayout;
    Layout9: TLayout;
    PathLabel20: TPathLabel;
    Label8: TLabel;
    Label10: TLabel;
    procedure ListBoxItemsDblClick(Sender: TObject);
    procedure ActionEscExecute(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FRegistry: TNodeRegistry;
    FOnSelectNode: TProc<string>;
    FFilterGraph: TNodeGraph;
    FOwnedFilterGraph: TNodeGraph;
    FSourcePinId: string;
    FHasPinFilter: Boolean;
    function IsDefinitionAllowed(Definition: TNodeDefinition): Boolean;
    procedure SearchChanged(Sender: TObject);
    procedure FillList;
    procedure SetOnSelectNode(const Value: TProc<string>);
  protected
    procedure DoOnSettingChange; override;
  public
    SelectedNodeType: string;
    // PinDirection is the required direction on the candidate node (Data pins).
    procedure FilterValue(PinDirection: TPinDirection; PinKind: TNodeValueKind);
    procedure FilterForPin(AGraph: TNodeGraph; ASourcePin: TNodePin);
    constructor CreateSearch(AOwner: TComponent; ARegistry: TNodeRegistry); reintroduce;
    destructor Destroy; override;
    property OnSelectNode: TProc<string> read FOnSelectNode write SetOnSelectNode;
  end;

var
  FormNodeEditorSearch: TFormNodeEditorSearch;

implementation

{$R *.fmx}

{ TFormNodeEditorSearch }

procedure TFormNodeEditorSearch.ActionEscExecute(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

constructor TFormNodeEditorSearch.CreateSearch(AOwner: TComponent; ARegistry: TNodeRegistry);
begin
  inherited Create(AOwner);
  if Application.MainForm <> nil then
    StyleBook := Application.MainForm.StyleBook
  else if AOwner is TCustomForm then
    StyleBook := TCustomForm(AOwner).StyleBook;
  FRegistry := ARegistry;
  SelectedNodeType := '';
  // FillList combines metadata text matching with pin compatibility. Do not let
  // the built-in caption-only predicate filter the rebuilt list a second time.
  SearchBoxFilter.Model.SearchResponder := nil;
  SearchBoxFilter.OnChangeTracking := SearchChanged;
  FillList;
end;

procedure TFormNodeEditorSearch.DoOnSettingChange;
begin
  inherited;
end;

destructor TFormNodeEditorSearch.Destroy;
begin
  FOwnedFilterGraph.Free;
  inherited;
end;

function TFormNodeEditorSearch.IsDefinitionAllowed(Definition: TNodeDefinition): Boolean;
begin
  Result := False;
  if (Definition = nil) or Definition.Hidden then
    Exit;
  if not FHasPinFilter then
    Exit(True);
  if FFilterGraph = nil then
    Exit;
  var Source := FFilterGraph.FindPinById(FSourcePinId);
  if not FFilterGraph.IsPinAvailable(Source) then
    Exit;
  var Node := FRegistry.CreateNode(Definition.NodeType, TPointF.Zero);
  try
    Result := FFilterGraph.FindCompatiblePin(Source, Node) <> nil;
  finally
    Node.Free;
  end;
end;

procedure TFormNodeEditorSearch.SearchChanged(Sender: TObject);
begin
  FillList;
end;

procedure TFormNodeEditorSearch.FillList;
begin
  ListBoxItems.Items.BeginUpdate;
  try
    ListBoxItems.Items.Clear;
    SelectedNodeType := '';
    var CurCategory := '';
    var FirstItem: TListBoxItem := nil;
    for var Item in FRegistry do
    begin
      if not Item.MatchesFilter(SearchBoxFilter.Text) or not IsDefinitionAllowed(Item) then
        Continue;
      if CurCategory <> Item.Category then
      begin
        var Header := TListBoxGroupHeader.Create(ListBoxItems);
        Header.Text := Item.Category;
        ListBoxItems.AddObject(Header);
        CurCategory := Item.Category;
      end;
      var ListItem := TListBoxItem.Create(ListBoxItems);
      ListItem.TagString := Item.NodeType;
      ListItem.ItemData.Detail := Item.Description;
      ListItem.StyleLookup := 'listboxitemstyle_nodedetail';
      ListItem.Text := Item.Caption;
      ListItem.StylesData['background.Fill.Color'] := ChangeAlpha(Item.Color, $64);
      ListItem.StylesData['background.Stroke.Color'] := Item.Color;
      ListItem.StylesData['icon_bg.Fill.Color'] := Item.Color;
      ListItem.StylesData['path.Data.Data'] := Item.IconPath;
      ListBoxItems.AddObject(ListItem);
      if FirstItem = nil then
        FirstItem := ListItem;
    end;
    if FirstItem <> nil then
      ListBoxItems.ItemIndex := FirstItem.Index
    else
      ListBoxItems.ItemIndex := -1;
  finally
    ListBoxItems.Items.EndUpdate;
  end;
end;

procedure TFormNodeEditorSearch.FilterForPin(AGraph: TNodeGraph; ASourcePin: TNodePin);
begin
  if AGraph <> FOwnedFilterGraph then
    FreeAndNil(FOwnedFilterGraph);
  FFilterGraph := AGraph;
  FSourcePinId := if ASourcePin <> nil then ASourcePin.Id else '';
  FHasPinFilter := True;
  FillList;
end;

procedure TFormNodeEditorSearch.FilterValue(PinDirection: TPinDirection; PinKind: TNodeValueKind);
begin
  var Graph := TNodeGraph.Create;
  try
    var SourceNode := TDefaultNode.Create;
    Graph.AddNode(SourceNode);
    var Pin := if PinDirection = TPinDirection.Input then
      SourceNode.AddOutputPin('Source', PinKind, False, TPinKind.Data) else
      SourceNode.AddInputPin('Source', PinKind, False, TPinKind.Data);
    FilterForPin(Graph, Pin);
    FOwnedFilterGraph := Graph;
    Graph := nil;
  finally
    Graph.Free;
  end;
end;

procedure TFormNodeEditorSearch.FormShow(Sender: TObject);
begin
  DoOnSettingChange;
  FillList;
  SearchBoxFilter.SetFocus;
end;

procedure TFormNodeEditorSearch.ListBoxItemsDblClick(Sender: TObject);
begin
  if (ListBoxItems.Selected = nil) or ListBoxItems.Selected.TagString.IsEmpty then
    Exit;
  var NodeType := ListBoxItems.Selected.TagString;
  // Re-resolve the source by Id: it can disappear or become occupied while open.
  if not IsDefinitionAllowed(FRegistry.FindItem(NodeType)) then
  begin
    FillList;
    Exit;
  end;
  SelectedNodeType := NodeType;
  ModalResult := mrOk;

  var Proc: TProc<string> := FOnSelectNode;
  if Proc <> nil then
    FOnSelectNode(SelectedNodeType);
end;

procedure TFormNodeEditorSearch.SetOnSelectNode(const Value: TProc<string>);
begin
  FOnSelectNode := Value;
end;

end.

