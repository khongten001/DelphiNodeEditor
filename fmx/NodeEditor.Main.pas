unit NodeEditor.Main;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.NodeEditor, FMX.Edit,
  FMX.Edit.Style.New, FMX.Grid.Style, FMX.Layouts, FMX.Menus, FMX.EditBox,
  FMX.SpinBox, FMX.Filter.Effects, FMX.Colors, FMX.Memo.Types, FMX.ScrollBox,
  FMX.Memo, System.Rtti, FMX.Grid, FMX.Objects, FMX.NodeEditor.Node,
  FMX.NodeEditor.Node.Defaults, FMX.NodeEditor.Parser.JSONDocument, FMX.NodeEditor.Types,
  FMX.Ani, FMX.ExtCtrls, FMX.TabControl, FMX.ComboTrackBar, FMX.ListBox,
  FMX.ComboEdit, WinUI3.Form, WinUI3.Frame.Inner.Dialog, FMX.SearchBox,
  System.Math.Vectors, System.ImageList, FMX.ImgList, NodeEditor.LegendItem,
  FMX.NodeEditor.Executor.Runtime,
  NodeEditor.Inspector.Item.Float, NodeEditor.Inspector.Item.Color,
  NodeEditor.Inspector.Item, NodeEditor.Inspector.Item.Bitmap,
  NodeEditor.Inspector.Item.Text, NodeEditor.Inspector.Item.Int,
  NodeEditor.Inspector.Item.Bool, NodeEditor.Inspector.Item.Memo,
  NodeEditor.Inspector.Item.Point;

type
  {$SCOPEDENUMS ON}
  TLogKind = (None, Info, Warn, Error, Succ);

  TFormMain = class(TWinUIForm)
    LayoutRender: TLayout;
    LayoutLeft: TLayout;
    StyleBookWinUI3Light: TStyleBook;
    PanelInspector: TPanel;
    VertScrollBox1: TVertScrollBox;
    SpinBoxNodeWidth: TSpinBox;
    Label4: TLabel;
    SpinBoxNodeHeight: TSpinBox;
    Label6: TLabel;
    Layout13: TLayout;
    ButtonNodeApply: TButton;
    ButtonNodeRevert: TButton;
    StyleBookWinUI3: TStyleBook;
    StatusBar: TStatusBar;
    LabelStat1: TLabel;
    LabelStat4: TLabel;
    LabelStat3: TLabel;
    LabelStat2: TLabel;
    LabelStat5: TLabel;
    LayoutClient: TLayout;
    SaveDialogJSON: TSaveDialog;
    OpenDialogJSON: TOpenDialog;
    LayoutRight: TLayout;
    Panel2: TPanel;
    VertScrollBoxRight: TVertScrollBox;
    LayoutNavigator: TLayout;
    RectangleNav: TRectangle;
    Layout15: TLayout;
    PathLabel1: TPathLabel;
    Label2: TLabel;
    ButtonColNavi: TButton;
    Panel3: TPanel;
    PanelEditor: TPanel;
    LayoutTransform: TLayout;
    Layout12: TLayout;
    PathLabel8: TPathLabel;
    Label11: TLabel;
    ButtonColTransform: TButton;
    Panel7: TPanel;
    Layout18: TLayout;
    SpinBoxNodeX: TSpinBox;
    Label3: TLabel;
    SpinBoxNodeY: TSpinBox;
    Label5: TLabel;
    Layout19: TLayout;
    LayoutNodeInfo: TLayout;
    Layout6: TLayout;
    PathLabel9: TPathLabel;
    LabelNodeType: TLabel;
    ButtonNodeInfo: TButton;
    Panel8: TPanel;
    Layout4: TLayout;
    EditNodeTitle: TEdit;
    CheckBoxNodeCollapsed: TCheckBox;
    ComboColorBoxNodeHeadColor: TComboColorBox;
    Label9: TLabel;
    LayoutNodeData: TLayout;
    Layout20: TLayout;
    PathLabel11: TPathLabel;
    Label7: TLabel;
    ButtonNodeData: TButton;
    Panel10: TPanel;
    PopupMenuZoom: TPopupMenu;
    MenuItem7: TMenuItem;
    MenuItem8: TMenuItem;
    MenuItem9: TMenuItem;
    MenuItem10: TMenuItem;
    MenuItem11: TMenuItem;
    MenuItem12: TMenuItem;
    MenuItem13: TMenuItem;
    MenuItem14: TMenuItem;
    MemoNodeComment: TMemo;
    LayoutHead: TLayout;
    LayoutCaption: TLayout;
    ButtonSettings: TButton;
    ButtonWinMin: TButton;
    ButtonWinMax: TButton;
    ButtonWinClose: TButton;
    LabelTitle: TLabel;
    LayoutHeadIcon: TLayout;
    ImageIcon: TImage;
    MenuBarMain: TMenuBar;
    MenuItemFile: TMenuItem;
    MenuItemFileNew: TMenuItem;
    MenuItem1: TMenuItem;
    MenuItemFileSave: TMenuItem;
    MenuItemFileLoad: TMenuItem;
    MenuItemFileExit: TMenuItem;
    MenuItemEdit: TMenuItem;
    MenuItemEditUndo: TMenuItem;
    MenuItemEditRedo: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItemEditCopy: TMenuItem;
    MenuItemEditPaste: TMenuItem;
    MenuItemEditDelete: TMenuItem;
    MenuItem5: TMenuItem;
    MenuItemEditDup: TMenuItem;
    MenuItem6: TMenuItem;
    MenuItemEditToFront: TMenuItem;
    MenuItemEditToBack: TMenuItem;
    MenuItem3: TMenuItem;
    MenuItemEditDeselect: TMenuItem;
    MenuItemGraph: TMenuItem;
    MenuItemGraphValidate: TMenuItem;
    MenuItemJSONLoad: TMenuItem;
    MenuItemJSONSave: TMenuItem;
    LayoutHeadZoom: TLayout;
    Panel5: TPanel;
    PathLabel7: TPathLabel;
    ButtonZoomIn2: TButton;
    ButtonZoomOut2: TButton;
    ButtonZoom: TButton;
    PopupZoom: TPopup;
    Panel11: TPanel;
    ButtonZoomIn: TButton;
    ButtonZoomToFit: TButton;
    ButtonZoomOut: TButton;
    ButtonZoomTo200: TButton;
    ButtonZoomTo100: TButton;
    ButtonZoomTo50: TButton;
    Panel12: TPanel;
    Panel13: TPanel;
    SizeGrip: TSizeGrip;
    PopupTheme: TPopup;
    Panel61: TPanel;
    PopupBoxStyle: TPopupBox;
    ComboColorBoxAccentColor: TComboColorBox;
    ComboColorBoxThemeGradient1: TComboColorBox;
    ComboColorBoxThemeGradient2: TComboColorBox;
    Label122: TLabel;
    Label123: TLabel;
    Layout10: TLayout;
    Button309: TButton;
    Label124: TLabel;
    CheckBoxCustomTitle: TCheckBox;
    CheckBoxCustomAccent: TCheckBox;
    MenuItem15: TMenuItem;
    MenuItem17: TMenuItem;
    ButtonZoomReset: TButton;
    ButtonZoomToSelect: TButton;
    ImageListDummy: TImageList;
    ButtonUndo: TButton;
    ButtonRedo: TButton;
    PathLabel26: TPathLabel;
    PathLabel28: TPathLabel;
    MenuItem4: TMenuItem;
    MenuItemDemoExec: TMenuItem;
    LayoutDebug: TLayout;
    ButtonRun: TButton;
    PathLabel22: TPathLabel;
    ButtonDebugToggleBreak: TButton;
    PathLabel30: TPathLabel;
    ButtonDebugContinue: TButton;
    PathLabel31: TPathLabel;
    ButtonDebugStepOver: TButton;
    PathLabel32: TPathLabel;
    ButtonDebugStepInto: TButton;
    PathLabel33: TPathLabel;
    ButtonDebugStop: TButton;
    PathLabel34: TPathLabel;
    ButtonDebugPause: TButton;
    PathLabel51: TPathLabel;
    ButtonDebugClearBreaks: TButton;
    PathLabel52: TPathLabel;
    Panel14: TPanel;
    Panel21: TPanel;
    Panel22: TPanel;
    Panel23: TPanel;
    MenuItemRun: TMenuItem;
    MenuItemRunRun: TMenuItem;
    MenuItem18: TMenuItem;
    MenuItemRunPause: TMenuItem;
    MenuItemRunReset: TMenuItem;
    MenuItemRunStepOver: TMenuItem;
    MenuItemRunTraceInto: TMenuItem;
    MenuItem21: TMenuItem;
    MenuItemRunContinue: TMenuItem;
    MenuItem16: TMenuItem;
    MenuItemRunBreakpoints: TMenuItem;
    MenuItemRunToggleBreakpoint: TMenuItem;
    MenuItem22: TMenuItem;
    MenuItemRunClearBreakpoints: TMenuItem;
    MenuItem19: TMenuItem;
    MenuItemGraphClear: TMenuItem;
    ExpanderMessages: TExpander;
    MemoLog: TMemo;
    LayoutOverlay: TLayout;
    ListBoxMessages: TListBox;
    VertScrollBoxProps: TVertScrollBox;
    MenuItem20: TMenuItem;
    Panel18: TPanel;
    Layout25: TLayout;
    RadioButtonToolsHistory: TRadioButton;
    PathLabel36: TPathLabel;
    RadioButtonToolsAlign: TRadioButton;
    PathLabel37: TPathLabel;
    RadioButtonToolsLegend: TRadioButton;
    PathLabel38: TPathLabel;
    RadioButtonToolsLibrary: TRadioButton;
    PathLabel29: TPathLabel;
    TabControlTools: TTabControl;
    TabItemHistory: TTabItem;
    Layout26: TLayout;
    Layout27: TLayout;
    PathLabel27: TPathLabel;
    Label20: TLabel;
    Panel6: TPanel;
    ListBoxExecutedCommands: TListBox;
    ListBoxItem13: TListBoxItem;
    TabItemLegend: TTabItem;
    Layout14: TLayout;
    Layout22: TLayout;
    PathLabel35: TPathLabel;
    Label18: TLabel;
    Panel15: TPanel;
    VertScrollBox3: TVertScrollBox;
    FrameLegendItem1: TFrameLegendItem;
    FrameLegendItem2: TFrameLegendItem;
    FrameLegendItem3: TFrameLegendItem;
    FrameLegendItem4: TFrameLegendItem;
    FrameLegendItem5: TFrameLegendItem;
    FrameLegendItem6: TFrameLegendItem;
    FrameLegendItem7: TFrameLegendItem;
    Label35: TLabel;
    FrameLegendItem9: TFrameLegendItem;
    FrameLegendItem10: TFrameLegendItem;
    FrameLegendItem11: TFrameLegendItem;
    FrameLegendItem12: TFrameLegendItem;
    FrameLegendItem13: TFrameLegendItem;
    FrameLegendItem14: TFrameLegendItem;
    FrameLegendItem15: TFrameLegendItem;
    Label36: TLabel;
    Panel19: TPanel;
    Label37: TLabel;
    Panel20: TPanel;
    FrameLegendItem8: TFrameLegendItem;
    Button11: TButton;
    TabItemAlign: TTabItem;
    Layout29: TLayout;
    Layout30: TLayout;
    PathLabel39: TPathLabel;
    Label19: TLabel;
    Panel17: TPanel;
    VertScrollBox2: TVertScrollBox;
    ButtonAlignLeft: TButton;
    PathLabel40: TPathLabel;
    Label24: TLabel;
    ButtonAlignVert: TButton;
    PathLabel41: TPathLabel;
    Label29: TLabel;
    ButtonAlignHorz: TButton;
    PathLabel42: TPathLabel;
    Label28: TLabel;
    ButtonAlignBottom: TButton;
    PathLabel43: TPathLabel;
    Label27: TLabel;
    ButtonAlignRight: TButton;
    PathLabel44: TPathLabel;
    Label26: TLabel;
    ButtonAlignTop: TButton;
    PathLabel45: TPathLabel;
    Label25: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    ButtonMatchHeight: TButton;
    PathLabel46: TPathLabel;
    Label32: TLabel;
    ButtonMatchBoth: TButton;
    PathLabel47: TPathLabel;
    Label34: TLabel;
    Label23: TLabel;
    ButtonDistrHorz: TButton;
    PathLabel48: TPathLabel;
    Label30: TLabel;
    ButtonDistrVert: TButton;
    PathLabel49: TPathLabel;
    Label31: TLabel;
    ButtonMatchWidth: TButton;
    PathLabel50: TPathLabel;
    Label33: TLabel;
    TabItemToolsLibrary: TTabItem;
    Layout23: TLayout;
    Layout24: TLayout;
    PathLabel21: TPathLabel;
    Label17: TLabel;
    Panel16: TPanel;
    ListBoxRegistry: TListBox;
    ListBoxGroupHeader1: TListBoxGroupHeader;
    ListBoxItem1: TListBoxItem;
    ListBoxItem4: TListBoxItem;
    ListBoxItem3: TListBoxItem;
    ListBoxItem2: TListBoxItem;
    ListBoxGroupHeader2: TListBoxGroupHeader;
    ListBoxItem5: TListBoxItem;
    ListBoxItem6: TListBoxItem;
    ListBoxItem7: TListBoxItem;
    ListBoxItem8: TListBoxItem;
    ListBoxGroupHeader3: TListBoxGroupHeader;
    ListBoxItem9: TListBoxItem;
    ListBoxItem10: TListBoxItem;
    ListBoxItem11: TListBoxItem;
    ListBoxItem12: TListBoxItem;
    SearchBox1: TSearchBox;
    Layout28: TLayout;
    Layout9: TLayout;
    PathLabel20: TPathLabel;
    Label8: TLabel;
    Label10: TLabel;
    TabItemSettings: TTabItem;
    LayoutSettingsView: TLayout;
    Layout8: TLayout;
    PathLabel10: TPathLabel;
    Label1: TLabel;
    Button7: TButton;
    Panel9: TPanel;
    SpinBoxSize: TSpinBox;
    Label14: TLabel;
    PathLabel15: TPathLabel;
    CheckBoxShowFrameTime: TCheckBox;
    PathLabel16: TPathLabel;
    CheckBoxShowGrid: TCheckBox;
    PathLabel14: TPathLabel;
    CheckBoxShowAxes: TCheckBox;
    PathLabel17: TPathLabel;
    CheckBoxShowSnapGuides: TCheckBox;
    PathLabel18: TPathLabel;
    ComboBoxVisualLinkType: TComboBox;
    Label16: TLabel;
    PathLabel24: TPathLabel;
    CheckBoxLinkGradient: TCheckBox;
    PathLabel25: TPathLabel;
    CheckBoxLinksOverNodes: TCheckBox;
    PathLabel53: TPathLabel;
    LayoutSettingsBehaviour: TLayout;
    Layout16: TLayout;
    PathLabel2: TPathLabel;
    Label13: TLabel;
    Button2: TButton;
    Panel4: TPanel;
    CheckBoxSnapToGrid: TCheckBox;
    PathLabel12: TPathLabel;
    CheckBoxSnapToNodes: TCheckBox;
    PathLabel13: TPathLabel;
    CheckBoxLockedAll: TCheckBox;
    PathLabel19: TPathLabel;
    RadioButtonToolsSettings: TRadioButton;
    PathLabel3: TPathLabel;
    VertScrollBoxSettings: TVertScrollBox;
    Button12: TButton;
    Button10: TButton;
    Button9: TButton;
    Button13: TButton;
    LabelNoData: TLabel;
    CheckBoxPanAnimation: TCheckBox;
    PathLabel4: TPathLabel;
    TimerLoading: TTimer;
    HorzScrollBoxDebug: THorzScrollBox;
    Layout1: TLayout;
    Layout2: TLayout;
    PathLabel5: TPathLabel;
    Label12: TLabel;
    Button1: TButton;
    Panel1: TPanel;
    CheckBoxDebugControls: TCheckBox;
    PathLabel6: TPathLabel;
    PanelDebugLayer: TPanel;
    LayoutDebugValues: TLayout;
    LayoutStack: TLayout;
    SplitterDebugStack: TSplitter;
    LabelDebugState: TLabel;
    ListBoxDebugFrames: TListBox;
    LabelDebugValues: TLabel;
    MemoDebugValues: TMemo;
    procedure ListBoxDebugFramesChange(Sender: TObject);
    procedure ListBoxDebugFramesDblClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure MenuItemFileLoadClick(Sender: TObject);
    procedure MenuItemFileNewClick(Sender: TObject);
    procedure MenuItemFileSaveClick(Sender: TObject);
    procedure MenuItemEditCopyClick(Sender: TObject);
    procedure MenuItemEditDeleteClick(Sender: TObject);
    procedure MenuItemEditDupClick(Sender: TObject);
    procedure MenuItemEditPasteClick(Sender: TObject);
    procedure MenuItemEditRedoClick(Sender: TObject);
    procedure MenuItemEditUndoClick(Sender: TObject);
    procedure MenuItemGraphValidateClick(Sender: TObject);
    procedure MenuItemEditDeselectClick(Sender: TObject);
    procedure MenuItemEditToFrontClick(Sender: TObject);
    procedure MenuItemEditToBackClick(Sender: TObject);
    procedure SpinBoxSizeChange(Sender: TObject);
    procedure ButtonNodeApplyClick(Sender: TObject);
    procedure ButtonNodeRevertClick(Sender: TObject);
    procedure MenuItemJSONLoadClick(Sender: TObject);
    procedure MenuItemJSONSaveClick(Sender: TObject);
    procedure CheckBoxSnapToGridChange(Sender: TObject);
    procedure MenuItemFileExitClick(Sender: TObject);
    procedure ButtonZoomClick(Sender: TObject);
    procedure ButtonZoomInClick(Sender: TObject);
    procedure ButtonZoomOutClick(Sender: TObject);
    procedure ButtonZoomToFitClick(Sender: TObject);
    procedure ButtonZoomTo50Click(Sender: TObject);
    procedure ButtonZoomTo100Click(Sender: TObject);
    procedure ButtonZoomTo200Click(Sender: TObject);
    procedure ButtonSettingsClick(Sender: TObject);
    procedure CheckBoxCustomAccentChange(Sender: TObject);
    procedure CheckBoxCustomTitleChange(Sender: TObject);
    procedure ComboColorBoxAccentColorChange(Sender: TObject);
    procedure ComboColorBoxThemeGradient1Change(Sender: TObject);
    procedure PopupBoxStyleChange(Sender: TObject);
    procedure Button309Click(Sender: TObject);
    procedure ListBoxRegistryDragOver(Sender: TObject; const Data: TDragObject; const Point: TPointF; var Operation: TDragOperation);
    procedure ButtonZoomResetClick(Sender: TObject);
    procedure ButtonZoomToSelectClick(Sender: TObject);
    procedure ComboBoxVisualLinkTypeChange(Sender: TObject);
    procedure ChangeToolsTab(Sender: TObject);
    procedure ButtonAlignLeftClick(Sender: TObject);
    procedure ButtonAlignTopClick(Sender: TObject);
    procedure ButtonAlignRightClick(Sender: TObject);
    procedure ButtonAlignBottomClick(Sender: TObject);
    procedure ButtonAlignHorzClick(Sender: TObject);
    procedure ButtonAlignVertClick(Sender: TObject);
    procedure ButtonDistrHorzClick(Sender: TObject);
    procedure ButtonDistrVertClick(Sender: TObject);
    procedure ButtonMatchHeightClick(Sender: TObject);
    procedure ButtonMatchWidthClick(Sender: TObject);
    procedure ButtonMatchBothClick(Sender: TObject);
    procedure ButtonUndoClick(Sender: TObject);
    procedure ButtonRedoClick(Sender: TObject);
    procedure MenuItemDemoExecClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure ButtonRunClick(Sender: TObject);
    procedure ButtonDebugToggleBreakClick(Sender: TObject);
    procedure ButtonDebugContinueClick(Sender: TObject);
    procedure ButtonDebugStepOverClick(Sender: TObject);
    procedure ButtonDebugStepIntoClick(Sender: TObject);
    procedure ButtonDebugStopClick(Sender: TObject);
    procedure ButtonDebugPauseClick(Sender: TObject);
    procedure ButtonDebugClearBreaksClick(Sender: TObject);
    procedure MenuItemGraphClearClick(Sender: TObject);
    procedure ButtonColTransformClick(Sender: TObject);
    procedure ButtonNodeInfoClick(Sender: TObject);
    procedure ButtonNodeDataClick(Sender: TObject);
    procedure ButtonColNaviClick(Sender: TObject);
    procedure TimerLoadingTimer(Sender: TObject);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure PaintRects(const UpdateRects: array of TRectF); override;
  private
    FEditor: TNodeEditor;
    FRefreshingDebugStack: Boolean;
    FJsonNodeEditor: TJsonNodeEditor;
    FJSONImportDialog: TFrameInnerDialog;

    FDidInitialFrame: Boolean;
    FNodeUpdating: Boolean;
    FAppendSourcePinId: string;
    FAppendPosition: TPointF;

    procedure JSONImportFinished(Sender: TObject; Success: Boolean; const ErrorMessage: string);
    procedure CloseJSONImportProgress;
    procedure BuildEditorArea;
    procedure RegisterCustomNodes;

    { Event handlers — editor }
    procedure OnSelectionChanged(Sender: TObject);
    procedure OnNodeChanged(Sender: TObject; ANode: TCustomNode);

    { Helpers }
    procedure UpdateStatus;
    procedure RefreshDebugStack;
    procedure RefreshDebugValues;
    procedure AddDebugFrame(ANode: TCustomNode; Depth: Integer;
      IsCurrent: Boolean; var FrameCount: Integer);
    procedure RefreshFromSelection;
    procedure ClearAllSections;
    procedure OnUpdatedStatus(Sender: TObject);
    procedure FOnEditorPaint(Sender: TObject; Canvas: TCanvas; const ARect: TRectF);
    procedure UpdateNodeRegistry;
    procedure FOnItemOver(Sender: TObject; const Data: TDragObject; const Point: TPointF; var Operation: TDragOperation);
    procedure OnHistoryChanged(Sender: TObject);
    procedure OnEditorExecutionStateChanged(Sender: TObject);
    procedure OnEditorExecutionNodeChanged(Sender: TObject; ANode: TExecutableNode);
    procedure OnEditorExecutionFinished(Sender: TObject; Success: boolean; const ErrorMessage: string);
    procedure OnEditorCompatibleNodeRequest(Sender: TObject; ASourcePin: TNodePin; const Position: TPointF);
    function GetNodeRuntimeInfo(ANode: TExecutableNode): string;
    procedure InitDemoGraphExec;
    procedure FindNode(const Position: TPointF; const SourcePinId: string);
    procedure ShowCompatibleNodeSearch;
  protected
    OverTheme: integer;
    OverAccentColor: TAlphaColor;
    procedure DoOnSettingChange; override;
    procedure Log(const Text: string; Kind: TLogKind);
    procedure LogClear;
  public
    procedure ImportJSONFile(const FileName: string);
  end;

var
  FormMain: TFormMain;

implementation

uses
  System.JSON, System.Messaging, WinUI3.Dialogs,
  FMX.NodeEditor.Node.HTTP, FMX.NodeEditor.Node.Graphic,
  FMX.NodeEditor.Node.Engineering, FMX.NodeEditor.Form.Search,
  FMX.NodeEditor.Node.JSON, System.Threading, FMX.NodeEditor.Node.ControlFlow,
  WinUI3.Style, System.IOUtils, NodeEditor.Frame.Progress;

{$R *.fmx}

{ TFormMain }

procedure TFormMain.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if Assigned(FEditor) and FEditor.IsExecutionRunning then
  begin
    if TWinUIDialog.Show(Self, 'Warning', 'Execution is running. Stop it?', ['Yes', 'No', 'Cancel'], 2, 2, True) = 0 then
      FEditor.StopExecution
    else
      CanClose := False;
  end;
  if CanClose and Assigned(FJsonNodeEditor) then
  begin
    FJsonNodeEditor.CancelImportAndWait;
    CloseJSONImportProgress;
  end;
end;

procedure TFormMain.FormCreate(Sender: TObject);
begin
  OverAccentColor := SystemAccentColor;
  BeginUpdate;
  ComboColorBoxAccentColor.Color := OverAccentColor;
  EndUpdate;
  OverTheme := 2;
  SetSystemWindowControls(ButtonWinClose, ButtonWinMax, ButtonWinMin);
  CaptionControls := [LayoutCaption, LayoutHead];
  OffsetControls := [LayoutHead];
  TitleControls := [LabelTitle];
  IconControl := ImageIcon;
  {$IFDEF MSWINDOWS}
  HideTitleBar := True;
  {$ELSE}
  HideTitleBar := False;
  LayoutCaption.Visible := False;
  LabelTitle.Visible := False;
  LayoutHeadIcon.Visible := False;
  {$ENDIF}
  //
  ExpanderMessages.IsExpanded := True;
  ExpanderMessages.Height := 200;
  ExpanderMessages.IsExpanded := False;
  RadioButtonToolsLibrary.IsChecked := False;
  RadioButtonToolsLibrary.IsChecked := True;
  LogClear;
  //
  ClearAllSections;

  BuildEditorArea;
  RegisterCustomNodes;
  UpdateNodeRegistry;

  InitDemoGraphExec;
  RefreshDebugStack;
  UpdateStatus;
end;

procedure TFormMain.FormDestroy(Sender: TObject);
begin
  TThread.RemoveQueuedEvents(nil, ShowCompatibleNodeSearch);
  if Assigned(FJsonNodeEditor) then
  begin
    FJsonNodeEditor.OnImportFinished := nil;
    FreeAndNil(FJsonNodeEditor);
  end;
  CloseJSONImportProgress;
  FEditor.OnPaint := nil;

  FEditor.OnSelectionChanged := nil;
  FEditor.OnNodeChanged := nil;
  FEditor.OnUpdatedStatus := nil;

  FEditor.OnExecutionStateChanged := nil;
  FEditor.OnExecutionNodeChanged := nil;
  FEditor.OnExecutionFinished := nil;

  FEditor.Controller.OnChanged := nil;
end;

procedure TFormMain.FOnItemOver(Sender: TObject; const Data: TDragObject; const Point: TPointF; var Operation: TDragOperation);
begin
  Operation := TDragOperation.None;
end;

procedure TFormMain.UpdateNodeRegistry;
begin
  FEditor.Graph.Registry.SortByCategory;

  ListBoxRegistry.BeginUpdate;
  try
    ListBoxRegistry.Clear;
    ListBoxRegistry.HitTest := False;
    var CurCategory := '';
    for var Item in FEditor.Graph.Registry do
    begin
      if CurCategory <> Item.Category then
      begin
        var Header := TListBoxGroupHeader.Create(ListBoxRegistry);
        Header.Text := Item.Category;
        Header.HitTest := True;
        Header.OnDragOver := FOnItemOver;
        ListBoxRegistry.AddObject(Header);
        CurCategory := Item.Category;
      end;
      var ListItem := TListBoxItem.Create(ListBoxRegistry);
      ListItem.HitTest := True;
      ListItem.DragMode := TDragMode.dmAutomatic;
      ListItem.StyleLookup := 'listboxitemstyle_node';
      ListItem.OnDragOver := FOnItemOver;
      ListItem.Text := Item.Caption;
      ListItem.Hint := Item.Description;
      ListItem.TagString := Item.NodeType;
      ListItem.StylesData['background.Fill.Color'] := ChangeAlpha(Item.Color, $64);
      ListItem.StylesData['background.Stroke.Color'] := Item.Color;
      ListItem.StylesData['icon_bg.Fill.Color'] := Item.Color;
      ListItem.StylesData['path.Data.Data'] := Item.IconPath;
      ListBoxRegistry.AddObject(ListItem);
    end;
  finally
    ListBoxRegistry.EndUpdate;
  end;
end;

procedure TFormMain.FormShow(Sender: TObject);
begin
  if not FDidInitialFrame then
  begin
    FDidInitialFrame := True;
    FEditor.Fit;
  end;
end;

function TFormMain.GetNodeRuntimeInfo(ANode: TExecutableNode): string;
begin
  Result := ANode.Title;

  if (ANode = nil) or (FEditor = nil) or (FEditor.Debugger = nil) then
    Exit;

  with FEditor.ExecutionContext do
  begin
    if ANode is TForLoopNode then
    begin
      var Idx := NodeValueToIntDef(GetVariableValue('last_for_index_' + ANode.Id), -1);
      if Idx >= 0 then
        Result := ANode.Title + ' [i=' + IntToStr(Idx) + ']';
    end
    else if ANode is TIsPrimeFlagNode then
    begin
      var Idx := NodeValueToIntDef(GetVariableValue('last_prime_check_index'), -1);
      var B := GetVariableBool('last_prime_check_value', False);
      Result := Format('%s [index=%d, isPrime=%s]', [ANode.Title, Idx, BoolToStr(B, True)]);
    end
    else if ANode is TSetPrimeFlagNode then
    begin
      var Idx := NodeValueToIntDef(GetVariableValue('last_set_prime_index'), -1);
      var B := GetVariableBool('last_set_prime_value', False);
      Result := Format('%s [index=%d, value=%s]', [ANode.Title, Idx, BoolToStr(B, True)]);
    end
    else if ANode is TCollectPrimeNode then
    begin
      var Idx := NodeValueToIntDef(GetVariableValue('last_collected_prime'), -1);
      var S := GetVariableStr('primes', '');
      Result := Format('%s [prime=%d, list=%s]', [ANode.Title, Idx, S]);
    end
    else if ANode is TBranchNode then
    begin
      var B := GetVariableBool('BranchResult_' + ANode.Id, False);
      Result := Format('%s [condition=%s]', [ANode.Title, BoolToStr(B, True)]);
    end
    else if ANode is TPrintNode then
    begin
      var Str := GetVariableStr('Print_' + ANode.Id, '');
      Result := Format('%s: %s', [ANode.Title, Str]);
    end;
  end;
end;

procedure TFormMain.Button309Click(Sender: TObject);
begin
  Inc(OverTheme);
  if OverTheme > 2 then
    OverTheme := 1;
  DoOnSettingChange;
end;

procedure TFormMain.ButtonColNaviClick(Sender: TObject);
begin
  if LayoutNavigator.Height = 45 then
  begin
    LayoutNavigator.Height := LayoutNavigator.Tag;
    ButtonColNavi.StylesData['icon.RotationAngle'] := 0;
  end
  else
  begin
    LayoutNavigator.Height := 45;
    ButtonColNavi.StylesData['icon.RotationAngle'] := 180;
  end;
end;

procedure TFormMain.ButtonColTransformClick(Sender: TObject);
begin
  if LayoutTransform.Height = 45 then
  begin
    LayoutTransform.Height := LayoutTransform.Tag;
    ButtonColTransform.StylesData['icon.RotationAngle'] := 0;
  end
  else
  begin
    LayoutTransform.Height := 45;
    ButtonColTransform.StylesData['icon.RotationAngle'] := 180;
  end;
end;

procedure TFormMain.ButtonAlignBottomClick(Sender: TObject);
begin
  FEditor.Controller.AlignSelectedNodes(TAlignMode.Bottom);
end;

procedure TFormMain.ButtonAlignHorzClick(Sender: TObject);
begin

  FEditor.Controller.AlignSelectedNodes(TAlignMode.CenterHorizontal);
end;

procedure TFormMain.ButtonAlignLeftClick(Sender: TObject);
begin
  FEditor.Controller.AlignSelectedNodes(TAlignMode.Left);
end;

procedure TFormMain.ButtonAlignRightClick(Sender: TObject);
begin
  FEditor.Controller.AlignSelectedNodes(TAlignMode.Right);
end;

procedure TFormMain.ButtonAlignTopClick(Sender: TObject);
begin
  FEditor.Controller.AlignSelectedNodes(TAlignMode.Top);
end;

procedure TFormMain.ButtonAlignVertClick(Sender: TObject);
begin
  FEditor.Controller.AlignSelectedNodes(TAlignMode.CenterVertical);
end;

procedure TFormMain.AddDebugFrame(ANode: TCustomNode; Depth: Integer;
  IsCurrent: Boolean; var FrameCount: Integer);
begin
  if ANode = nil then
    Exit;
  // Reuse rows so a refresh never destroys a control in its event handler.
  var Item: TListBoxItem;
  if FrameCount < ListBoxDebugFrames.Count then
    Item := ListBoxDebugFrames.ListItems[FrameCount]
  else
  begin
    Item := TListBoxItem.Create(ListBoxDebugFrames);
    ListBoxDebugFrames.AddObject(Item);
  end;
  Item.Text := Format('#%d  %s', [Depth, ANode.Title]);
  if IsCurrent then
    Item.Text := 'Current: ' + Item.Text;
  Item.ItemData.Detail := ANode.NodeType;
  Item.TagString := ANode.Id;
  Item.Visible := True;
  Item.Enabled := True;
  Inc(FrameCount);
end;

procedure TFormMain.RefreshDebugStack;
begin
  if FEditor = nil then
    Exit;
  var Paused := FEditor.IsExecutionPaused;
  var Active := FEditor.IsExecutionRunning or Paused;
  PanelDebugLayer.Visible := Active;
  PanelInspector.Visible := not Active;
  FRefreshingDebugStack := True;
  ListBoxDebugFrames.BeginUpdate;
  try
    ListBoxDebugFrames.ItemIndex := -1;
    var FrameCount := 0;
    if Paused then
    begin
      // The worker waits for a main-thread command throughout this copy.
      var Stack := FEditor.Debugger.ExecutionStack;
      var Current := FEditor.CurrentDebugNode;
      var LastCaller := Stack.Count - 1;
      if (LastCaller >= 0) and (Stack[LastCaller].Node = Current) then
        Dec(LastCaller);
      AddDebugFrame(Current, LastCaller + 1, True, FrameCount);
      for var I := LastCaller downto 0 do
        AddDebugFrame(Stack[I].Node, Stack[I].Depth, False, FrameCount);
      LabelDebugState.Text := Format('Paused. Stack frames: %d', [FrameCount]);
    end
    else if Active then
      LabelDebugState.Text := 'Running. Pause to inspect the stack.'
    else
      LabelDebugState.Text := 'No active execution.';
    for var I := FrameCount to ListBoxDebugFrames.Count - 1 do
    begin
      var Item := ListBoxDebugFrames.ListItems[I];
      Item.IsSelected := False;
      Item.TagString := '';
      Item.Text := '';
      Item.ItemData.Detail := '';
      Item.Enabled := False;
      Item.Visible := False;
    end;
    if FrameCount > 0 then
      ListBoxDebugFrames.ItemIndex := 0;
  finally
    ListBoxDebugFrames.EndUpdate;
    FRefreshingDebugStack := False;
  end;
  RefreshDebugValues;
end;

procedure TFormMain.RefreshDebugValues;

  function ValueText(const Value: TValue): string;
  begin
    if Value.IsEmpty then
      Exit('<empty>');
    Result := NodeValueToStringDef(Value, '<unavailable>');
    Result := Result.Replace(#13, '\r').Replace(#10, '\n');
  end;

begin
  MemoDebugValues.Lines.BeginUpdate;
  try
    MemoDebugValues.Lines.Clear;
    if (FEditor = nil) or not FEditor.IsExecutionPaused then
    begin
      MemoDebugValues.Lines.Add('Pause execution to inspect values.');
      Exit;
    end;
    var Context := FEditor.ExecutionContext;
    if Context = nil then
      Exit;
    // Variables belong to the shared execution context, not individual frames.
    MemoDebugValues.Lines.Add('Context variables');
    var Names := TStringList.Create;
    try
      for var Name in Context.GetVariableNames do
        Names.Add(Name);
      Names.Sort;
      for var Name in Names do
        MemoDebugValues.Lines.Add(Name + ' = ' + ValueText(Context.GetVariableValue(Name)));
      if Names.Count = 0 then
        MemoDebugValues.Lines.Add('<none>');
    finally
      Names.Free;
    end;
    var Item := ListBoxDebugFrames.Selected;
    if (Item = nil) or Item.TagString.IsEmpty then
      Exit;
    var Node := FEditor.Graph.FindNodeById(Item.TagString);
    if Node = nil then
      Exit;
    MemoDebugValues.Lines.Add('');
    MemoDebugValues.Lines.Add('Frame: ' + Node.Title);
    // Inspect existing values only: evaluating a pin can run nodes or pause again.
    for var Direction := 0 to 1 do
    begin
      var Count := if Direction = 0 then Node.InputCount else Node.OutputCount;
      for var I := 0 to Count - 1 do
      begin
        var Pin := if Direction = 0 then Node.GetInput(I) else Node.GetOutput(I);
        if Pin.Kind <> TPinKind.Data then
          Continue;
        var Value: TValue;
        var Available := Context.TryGetPinValue(Pin, Value);
        if not Available and (Direction = 0) then
        begin
          var Link := FEditor.Graph.FindIncomingLink(Pin);
          if Link <> nil then
            Available := Context.TryGetPinValue(Link.FromPin, Value)
          else if Pin.DefaultValue <> '' then
          begin
            Value := Pin.DefaultValue;
            Available := True;
          end;
        end;
        var Text := if Available then ValueText(Value) else '<not evaluated>';
        var Prefix := if Direction = 0 then 'Input ' else 'Output ';
        MemoDebugValues.Lines.Add(Prefix + Pin.Name + ' = ' + Text);
      end;
    end;
  finally
    MemoDebugValues.Lines.EndUpdate;
  end;
end;

procedure TFormMain.ListBoxDebugFramesChange(Sender: TObject);
begin
  if not FRefreshingDebugStack then
    RefreshDebugValues;
end;

procedure TFormMain.ListBoxDebugFramesDblClick(Sender: TObject);
begin
  if not FEditor.IsExecutionPaused or (ListBoxDebugFrames.Selected = nil) then
    Exit;
  var Node := FEditor.Graph.FindNodeById(ListBoxDebugFrames.Selected.TagString);
  if Node <> nil then
  begin
    FEditor.SelectNode(Node, False);
    FEditor.FocusNode(Node);
  end;
end;

procedure TFormMain.ButtonDebugClearBreaksClick(Sender: TObject);
begin
  if Assigned(FEditor) then
  begin
    FEditor.ClearAllBreakpoints;
    Log('All breakpoints cleared', TLogKind.Info);
  end;
end;

procedure TFormMain.ButtonDebugContinueClick(Sender: TObject);
begin
  if Assigned(FEditor) then
    FEditor.ContinueExecution;
end;

procedure TFormMain.ButtonDebugPauseClick(Sender: TObject);
begin
  if Assigned(FEditor) then
  begin
    FEditor.PauseExecution;
    Log('Pause requested', TLogKind.Info);
  end;
end;

procedure TFormMain.ButtonDebugStepIntoClick(Sender: TObject);
begin
  if Assigned(FEditor) then
    FEditor.StepIntoExecution;
end;

procedure TFormMain.ButtonDebugStepOverClick(Sender: TObject);
begin
  if Assigned(FEditor) then
    FEditor.StepOverExecution;
end;

procedure TFormMain.ButtonDebugStopClick(Sender: TObject);
begin
  if Assigned(FEditor) then
  begin
    FEditor.StopExecution;
    Log('Execution stopped', TLogKind.Warn);
    FEditor.DebugViewMode := False;
    FEditor.CurrentDebugNode := nil;
  end;
end;

procedure TFormMain.ButtonDebugToggleBreakClick(Sender: TObject);
begin
  if Assigned(FEditor) and (FEditor.SelectedNodeCount > 0) then
  begin
    var Node := FEditor.GetSelectedNode(0);
    FEditor.ToggleBreakpoint(Node);
    Log('Breakpoint toggled on node: ' + Node.Title, TLogKind.Info);
  end;
end;

procedure TFormMain.ButtonDistrHorzClick(Sender: TObject);
begin
  FEditor.Controller.DistributeSelectedNodes(TDistributeMode.Horizontal);
end;

procedure TFormMain.ButtonDistrVertClick(Sender: TObject);
begin
  FEditor.Controller.DistributeSelectedNodes(TDistributeMode.Vertical);
end;

procedure TFormMain.ButtonMatchBothClick(Sender: TObject);
begin
  FEditor.Controller.MakeSelectedNodesSameSize(TMatchSizeMode.Both);
end;

procedure TFormMain.ButtonMatchHeightClick(Sender: TObject);
begin
  FEditor.Controller.MakeSelectedNodesSameSize(TMatchSizeMode.Height);
end;

procedure TFormMain.ButtonMatchWidthClick(Sender: TObject);
begin
  FEditor.Controller.MakeSelectedNodesSameSize(TMatchSizeMode.Width);
end;

procedure TFormMain.ButtonNodeApplyClick(Sender: TObject);
var
  OldJSON, NewJSON: string;
begin
  if FNodeUpdating then
    Exit;
  if (FEditor = nil) or (FEditor.SelectedNodeCount <> 1) then
    Exit;

  FEditor.StopExecution;
  var N := FEditor.GetSelectedNode(0);
  if N = nil then
    Exit;

  var OldObj := TJSONObject.Create;
  try
    N.SaveToJSON(OldObj);
    OldJSON := OldObj.ToJSON;
  finally
    OldObj.Free;
  end;

  N.Title := EditNodeTitle.Text;
  N.X := Round(SpinBoxNodeX.Value);
  N.Y := Round(SpinBoxNodeY.Value);
  N.Width := Round(SpinBoxNodeWidth.Value);
  N.Height := Round(SpinBoxNodeHeight.Value);

  N.HeaderColor := ComboColorBoxNodeHeadColor.Color;
  N.Collapsed := CheckBoxNodeCollapsed.IsChecked;

  N.CommentText := MemoNodeComment.Text;

  for var Control in VertScrollBoxProps.Content.Controls do
    if Control is TFrameInspectorItem then
    begin
      var Item := TFrameInspectorItem(Control);
      if not Item.IsChanged then
        Continue;
      var V := N.GetValue(Item.PropName);
      if not Assigned(V) then
        Continue;
      case V.Kind of
        TNodeValueKind.Float:
          V.FloatValue := Item.Value.AsExtended;
        TNodeValueKind.Integer:
          V.IntegerValue := Item.Value.AsInteger;
        TNodeValueKind.string:
          V.StringValue := Item.Value.AsString;
        TNodeValueKind.Boolean:
          V.BooleanValue := Item.Value.AsBoolean;
        TNodeValueKind.JSON:
          V.JSONValue := Item.Value.AsString;
        TNodeValueKind.Bitmap:
          begin
            var BO := TBitmapObject.Create;
            V.BitmapValue := BO;
            var BMP := TBitmap.Create;
            BO.SetBitmap(BMP);
            BMP.Assign(Item.Value.AsType<TBitmap>);
          end;
        TNodeValueKind.Color:
          V.ColorValue := Item.Value.AsType<TAlphaColor>;
        TNodeValueKind.Point:
          V.PointValue := Item.Value.AsType<TPointF>;
      end;
    end;
  N.UpdateNodeData;
  N.AutoLayoutPins;

  var NewObj := TJSONObject.Create;
  try
    N.SaveToJSON(NewObj);
    NewJSON := NewObj.ToJSON;
  finally
    NewObj.Free;
  end;

  FEditor.ExecuteNodePropertyChange(N, OldJSON, NewJSON);

  FEditor.Graph.DoGraphChanged;
  FEditor.Repaint;

  RefreshFromSelection;
end;

procedure TFormMain.ButtonNodeDataClick(Sender: TObject);
begin
  if LayoutNodeData.Height = 45 then
  begin
    LayoutNodeData.Height := LayoutNodeData.Tag;
    ButtonNodeData.StylesData['icon.RotationAngle'] := 0;
  end
  else
  begin
    LayoutNodeData.Height := 45;
    ButtonNodeData.StylesData['icon.RotationAngle'] := 180;
  end;
end;

procedure TFormMain.ButtonNodeInfoClick(Sender: TObject);
begin
  if LayoutNodeInfo.Height = 45 then
  begin
    LayoutNodeInfo.Height := LayoutNodeInfo.Tag;
    ButtonNodeInfo.StylesData['icon.RotationAngle'] := 0;
  end
  else
  begin
    LayoutNodeInfo.Height := 45;
    ButtonNodeInfo.StylesData['icon.RotationAngle'] := 180;
  end;
  LayoutNodeInfo.Repaint;
end;

procedure TFormMain.ButtonNodeRevertClick(Sender: TObject);
begin
  RefreshFromSelection;
end;

procedure TFormMain.ButtonRedoClick(Sender: TObject);
begin
  FEditor.Redo;
end;

procedure TFormMain.ButtonRunClick(Sender: TObject);
begin
  if FEditor.IsExecutionRunning then
    Exit;
  LogClear;
  if FEditor.ExecuteGraph then
  begin
    Log('Graph execution started...', TLogKind.Info);
    ExpanderMessages.IsExpanded := True;
    FEditor.DebugViewMode := True;
  end
  else
    Log('Failed to start: ' + FEditor.GetLastRuntimeError, TLogKind.Error);
end;

procedure TFormMain.ButtonSettingsClick(Sender: TObject);
begin
  PopupTheme.PlacementTarget := ButtonSettings;
  PopupTheme.Popup;
end;

procedure TFormMain.ButtonUndoClick(Sender: TObject);
begin
  FEditor.Undo;
end;

procedure TFormMain.ButtonZoomClick(Sender: TObject);
begin
  PopupZoom.PlacementTarget := ButtonZoom;
  PopupZoom.Placement := TPlacement.Bottom;
  PopupZoom.HorizontalOffset := -PopupZoom.Width + ButtonZoom.Width;
  PopupZoom.Popup;
end;

procedure TFormMain.ButtonZoomInClick(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.SetZoom(FEditor.Zoom + 0.25, FEditor.LocalRect.CenterPoint);
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomOutClick(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.SetZoom(FEditor.Zoom - 0.25, FEditor.LocalRect.CenterPoint);
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomResetClick(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.ResetView;
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomTo100Click(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.SetZoom(1, FEditor.LocalRect.CenterPoint);
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomTo200Click(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.SetZoom(2, FEditor.LocalRect.CenterPoint);
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomTo50Click(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.SetZoom(0.5, FEditor.LocalRect.CenterPoint.Round);
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomToFitClick(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  FEditor.Fit;
  UpdateStatus;
end;

procedure TFormMain.ButtonZoomToSelectClick(Sender: TObject);
begin
  PopupZoom.IsOpen := False;
  if FEditor.SelectedNodeCount > 0 then
    FEditor.FitSelection
  else
    FEditor.Fit;
  UpdateStatus;
end;

procedure TFormMain.FOnEditorPaint(Sender: TObject; Canvas: TCanvas; const ARect: TRectF);
begin
  //
end;

procedure TFormMain.BuildEditorArea;
begin
  FEditor := TNodeEditor.Create(LayoutRender);
  FEditor.Parent := LayoutRender;
  FEditor.Align := TAlignLayout.Client;
  FEditor.DebugMode := True;              // Enable debug visualization
  FEditor.DebugViewMode := False;
  FEditor.OnPaint := FOnEditorPaint;

  FEditor.OnSelectionChanged := OnSelectionChanged;
  FEditor.OnNodeChanged := OnNodeChanged;
  FEditor.OnUpdatedStatus := OnUpdatedStatus;
  FEditor.OnCompatibleNodeRequest := OnEditorCompatibleNodeRequest;

  FEditor.OnExecutionStateChanged := OnEditorExecutionStateChanged;
  FEditor.OnExecutionNodeChanged := OnEditorExecutionNodeChanged;
  FEditor.OnExecutionFinished := OnEditorExecutionFinished;

  FEditor.OnGraphChanged := OnHistoryChanged;

  FJsonNodeEditor := TJsonNodeEditor.Create(FEditor);
  FJsonNodeEditor.OnImportFinished := JSONImportFinished;

  CheckBoxSnapToGridChange(nil);
end;

procedure TFormMain.RegisterCustomNodes;
begin
  RegisterEngineeringNodes(FEditor.Graph.Registry);
  RegisterControlFlowNodes(FEditor.Graph.Registry);
  RegisterGraphicNodes(FEditor.Graph.Registry);
  RegisterJSONValueNodes(FEditor.Graph.Registry);
  RegisterHTTPNodes(FEditor.Graph.Registry);
end;

procedure TFormMain.SpinBoxSizeChange(Sender: TObject);
begin
  var V := Trunc(SpinBoxSize.Value);
  if V > 4 then
  begin
    FEditor.GridSize := V;
    UpdateStatus;
  end;
end;

procedure TFormMain.TimerLoadingTimer(Sender: TObject);
begin
  if Assigned(FrameProgress) then
  begin
    FrameProgress.ProgressBarValue.Value := FJsonNodeEditor.GetProgress * 100;
    FrameProgress.LabelMsg.Text := FJsonNodeEditor.GetProgressMsg;
  end;
end;

procedure TFormMain.InitDemoGraphExec;
var
  Seq: TSequence3Node;
  NConst, TwoConst: TIntConstNode;
  BoolTrue, BoolFalse: TBoolConstNode;
  PrimesNameConst, EmptyStrConst: TStringConstNode;
  ClearPrimes: TSetVariableNode;
  InitLoop, OuterLoop, InnerLoop, CollectLoop: TForLoopNode;
  SetPrimeInit: TSetPrimeFlagNode;
  ReadPrimeOuter, ReadPrimeCollect: TIsPrimeFlagNode;
  OuterBranch, CollectBranch: TBranchNode;
  MulP2: TMulExecNode;
  SetComposite: TSetPrimeFlagNode;
  CollectPrime: TCollectPrimeNode;
  Comment: TCommentNode;
begin
  LogClear;
  FEditor.BeginUpdate;
  try
    FEditor.Clear;

    NConst := TIntConstNode.Create('N = 50', 80, 80);
    NConst.SetupPins;
    NConst.FindValue('value').IntegerValue := 50;
    FEditor.AddNode(NConst);

    TwoConst := TIntConstNode.Create('2', 80, 200);
    TwoConst.SetupPins;
    TwoConst.FindValue('value').IntegerValue := 2;
    FEditor.AddNode(TwoConst);

    BoolTrue := TBoolConstNode.Create('True', 80, 320);
    BoolTrue.SetupPins;
    BoolTrue.FindValue('value').BooleanValue := True;
    FEditor.AddNode(BoolTrue);

    BoolFalse := TBoolConstNode.Create('False', 80, 440);
    BoolFalse.SetupPins;
    BoolFalse.FindValue('value').BooleanValue := False;
    FEditor.AddNode(BoolFalse);

    PrimesNameConst := TStringConstNode.Create('"primes"', 80, 560);
    PrimesNameConst.SetupPins;
    PrimesNameConst.FindValue('value').StringValue := 'primes';
    FEditor.AddNode(PrimesNameConst);

    EmptyStrConst := TStringConstNode.Create('""', 80, 680);
    EmptyStrConst.SetupPins;
    EmptyStrConst.FindValue('value').StringValue := '';
    FEditor.AddNode(EmptyStrConst);

    Seq := TSequence3Node.Create('Start / Main Sequence', 320, 80);
    Seq.SetupPins;
    while Seq.StepCount < 3 do
      Seq.AddStep;
    FEditor.AddNode(Seq);

    ClearPrimes := TSetVariableNode.Create('Set primes = ""', 600, 80);
    ClearPrimes.SetupPins;
    FEditor.AddNode(ClearPrimes);

    InitLoop := TForLoopNode.Create('Init i = 2..N', 600, 260);
    InitLoop.SetupPins;
    FEditor.AddNode(InitLoop);

    SetPrimeInit := TSetPrimeFlagNode.Create('Set prime_i = True', 880, 260);
    SetPrimeInit.SetupPins;
    FEditor.AddNode(SetPrimeInit);

    OuterLoop := TForLoopNode.Create('For p = 2..N', 600, 480);
    OuterLoop.SetupPins;
    FEditor.AddNode(OuterLoop);

    ReadPrimeOuter := TIsPrimeFlagNode.Create('Read prime_p', 880, 480);
    ReadPrimeOuter.SetupPins;
    FEditor.AddNode(ReadPrimeOuter);

    OuterBranch := TBranchNode.Create('If prime_p', 1140, 480);
    OuterBranch.SetupPins;
    FEditor.AddNode(OuterBranch);

    MulP2 := TMulExecNode.Create('p * 2', 1400, 440);
    MulP2.SetupPins;
    FEditor.AddNode(MulP2);

    InnerLoop := TForLoopNode.Create('For m = p*2 .. N step p', 1680, 440);
    InnerLoop.SetupPins;
    FEditor.AddNode(InnerLoop);

    SetComposite := TSetPrimeFlagNode.Create('Set prime_m = False', 1960, 440);
    SetComposite.SetupPins;
    FEditor.AddNode(SetComposite);

    CollectLoop := TForLoopNode.Create('Collect p = 2..N', 600, 760);
    CollectLoop.SetupPins;
    FEditor.AddNode(CollectLoop);

    ReadPrimeCollect := TIsPrimeFlagNode.Create('Read prime_p', 880, 760);
    ReadPrimeCollect.SetupPins;
    FEditor.AddNode(ReadPrimeCollect);

    CollectBranch := TBranchNode.Create('If prime_p', 1140, 760);
    CollectBranch.SetupPins;
    FEditor.AddNode(CollectBranch);

    CollectPrime := TCollectPrimeNode.Create('Collect prime', 1400, 760);
    CollectPrime.SetupPins;
    FEditor.AddNode(CollectPrime);

    Comment := TCommentNode.Create('Runtime-compatible sieve demo', 20, 10);
    Comment.CommentText := '''
      Full exec-flow:
      1) Clearing the primes row
      2) Initialize prime_i=True for i=2..N
      3) External loop by p
      4) If prime_p=True, then mark multiples
      5) Collecting the result in the primes variable
      ''';
    Comment.Width := 520;
    Comment.Height := 170;
    FEditor.AddNode(Comment);

    // DATA
    FEditor.Graph.AddLink(TNodeLink.Create(PrimesNameConst.GetOutput(0), ClearPrimes.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(EmptyStrConst.GetOutput(0), ClearPrimes.GetInput(2)));

    FEditor.Graph.AddLink(TNodeLink.Create(TwoConst.GetOutput(0), InitLoop.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(NConst.GetOutput(0), InitLoop.GetInput(2)));
    FEditor.Graph.AddLink(TNodeLink.Create(InitLoop.GetOutput(2), SetPrimeInit.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(BoolTrue.GetOutput(0), SetPrimeInit.GetInput(2)));

    FEditor.Graph.AddLink(TNodeLink.Create(TwoConst.GetOutput(0), OuterLoop.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(NConst.GetOutput(0), OuterLoop.GetInput(2)));
    FEditor.Graph.AddLink(TNodeLink.Create(OuterLoop.GetOutput(2), ReadPrimeOuter.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(ReadPrimeOuter.GetOutput(1), OuterBranch.GetInput(1)));

    FEditor.Graph.AddLink(TNodeLink.Create(OuterLoop.GetOutput(2), MulP2.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(TwoConst.GetOutput(0), MulP2.GetInput(2)));

    FEditor.Graph.AddLink(TNodeLink.Create(MulP2.GetOutput(1), InnerLoop.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(NConst.GetOutput(0), InnerLoop.GetInput(2)));
    FEditor.Graph.AddLink(TNodeLink.Create(OuterLoop.GetOutput(2), InnerLoop.GetInput(3)));

    FEditor.Graph.AddLink(TNodeLink.Create(InnerLoop.GetOutput(2), SetComposite.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(BoolFalse.GetOutput(0), SetComposite.GetInput(2)));

    FEditor.Graph.AddLink(TNodeLink.Create(TwoConst.GetOutput(0), CollectLoop.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(NConst.GetOutput(0), CollectLoop.GetInput(2)));
    FEditor.Graph.AddLink(TNodeLink.Create(CollectLoop.GetOutput(2), ReadPrimeCollect.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(ReadPrimeCollect.GetOutput(1), CollectBranch.GetInput(1)));
    FEditor.Graph.AddLink(TNodeLink.Create(CollectLoop.GetOutput(2), CollectPrime.GetInput(1)));

    // EXEC
    FEditor.Graph.AddLink(TNodeLink.Create(Seq.GetOutput(0), ClearPrimes.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(Seq.GetOutput(1), InitLoop.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(Seq.GetOutput(2), OuterLoop.GetInput(0)));

    FEditor.Graph.AddLink(TNodeLink.Create(InitLoop.GetOutput(0), SetPrimeInit.GetInput(0)));

    FEditor.Graph.AddLink(TNodeLink.Create(OuterLoop.GetOutput(0), ReadPrimeOuter.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(ReadPrimeOuter.GetOutput(0), OuterBranch.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(OuterBranch.GetOutput(0), MulP2.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(MulP2.GetOutput(0), InnerLoop.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(InnerLoop.GetOutput(0), SetComposite.GetInput(0)));

    FEditor.Graph.AddLink(TNodeLink.Create(OuterLoop.GetOutput(1), CollectLoop.GetInput(0)));

    FEditor.Graph.AddLink(TNodeLink.Create(CollectLoop.GetOutput(0), ReadPrimeCollect.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(ReadPrimeCollect.GetOutput(0), CollectBranch.GetInput(0)));
    FEditor.Graph.AddLink(TNodeLink.Create(CollectBranch.GetOutput(0), CollectPrime.GetInput(0)));

    FEditor.SelectNode(Seq, False);
  finally
    FEditor.EndUpdate;
  end;

  FEditor.Fit;
  Log('The complete exec graph of the sieve is loaded.', TLogKind.Succ);
end;

procedure TFormMain.ListBoxRegistryDragOver(Sender: TObject; const Data: TDragObject; const Point: TPointF; var Operation: TDragOperation);
begin
  Operation := TDragOperation.None;
end;

procedure TFormMain.Log(const Text: string; Kind: TLogKind);
begin
  var TimeStamp := FormatDateTime('hh:nn:ss', Now);
  LabelStat1.Text := Text;                    // старый вывод в статусбар

  var Item := TListBoxItem.Create(ListBoxMessages);
  Item.StyleLookup := 'listboxitemrightdetail';
  Item.Text := Text;
  Item.ItemData.Detail := TimeStamp;
  case Kind of
    TLogKind.None:
      begin
        //Item.StyledSettings := Item.StyledSettings - [TStyledSetting.FontColor];
        //Item.FontColor := TAlphaColors.White;
      end;
    TLogKind.Info:
      begin
        Item.StyledSettings := Item.StyledSettings - [TStyledSetting.FontColor];
        Item.FontColor := $FF008DEB;
      end;
    TLogKind.Warn:
      begin
        Item.StyledSettings := Item.StyledSettings - [TStyledSetting.FontColor];
        Item.FontColor := $FFDE7E00;
      end;
    TLogKind.Error:
      begin
        Item.StyledSettings := Item.StyledSettings - [TStyledSetting.FontColor];
        Item.FontColor := $FFFF4117;
      end;
    TLogKind.Succ:
      begin
        Item.StyledSettings := Item.StyledSettings - [TStyledSetting.FontColor];
        Item.FontColor := $FF00B20F;
      end;
  end;
  ListBoxMessages.AddObject(Item);
  ListBoxMessages.ItemIndex := ListBoxMessages.Count - 1;

  //MemoLog.Lines.Add(Format('[%s] %s', [TimeStamp, Text]));
  // Автоскролл вниз
  //MemoLog.ScrollBy(0, MemoLog.ViewportSize.Height, True);
end;

procedure TFormMain.LogClear;
begin
  MemoLog.Lines.Clear;
  ListBoxMessages.Clear;
end;

procedure TFormMain.MenuItemDemoExecClick(Sender: TObject);
begin
  InitDemoGraphExec;
end;

procedure TFormMain.MenuItemEditCopyClick(Sender: TObject);
begin
  FEditor.CopySelectionToClipboard;
  LabelStat5.Text := Format('Copied %d node(s)', [FEditor.SelectedNodeCount]);
end;

procedure TFormMain.MenuItemEditDeleteClick(Sender: TObject);
begin
  FEditor.DeleteSelection;
  RefreshFromSelection;
end;

procedure TFormMain.MenuItemEditDeselectClick(Sender: TObject);
begin
  FEditor.ClearSelection;
  RefreshFromSelection;
end;

procedure TFormMain.MenuItemEditDupClick(Sender: TObject);
begin
  FEditor.DuplicateSelection;
  RefreshFromSelection;
end;

procedure TFormMain.MenuItemEditPasteClick(Sender: TObject);
begin
  FEditor.PasteFromClipboard;
  RefreshFromSelection;
end;

procedure TFormMain.MenuItemEditRedoClick(Sender: TObject);
begin
  FEditor.Redo;
  RefreshFromSelection;
end;

procedure TFormMain.MenuItemEditToBackClick(Sender: TObject);
begin
  if FEditor.SelectedNodeCount = 0 then
    Exit;
  FEditor.SendNodeToBack(nil);
  LabelStat5.Text := 'Sent to back';
end;

procedure TFormMain.MenuItemEditToFrontClick(Sender: TObject);
begin
  if FEditor.SelectedNodeCount = 0 then
    Exit;
  FEditor.BringNodeToFront(nil);
  LabelStat5.Text := 'Brought to front';
end;

procedure TFormMain.MenuItemEditUndoClick(Sender: TObject);
begin
  FEditor.Undo;
  RefreshFromSelection;
end;

procedure TFormMain.MenuItemFileExitClick(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TFormMain.MenuItemFileLoadClick(Sender: TObject);
begin
  if OpenDialogJSON.Execute then
  begin
    FEditor.LoadFromFile(OpenDialogJSON.FileName);
    RefreshFromSelection;
    FEditor.Fit;
    LabelStat5.Text := 'Loaded: ' + ExtractFileName(OpenDialogJSON.FileName);
  end;
end;

procedure TFormMain.MenuItemFileNewClick(Sender: TObject);
begin
  //if MessageDlg('Clear current graph?',
  //  mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FEditor.Clear;
    RefreshFromSelection;
  end;
end;

procedure TFormMain.MenuItemFileSaveClick(Sender: TObject);
begin
  if SaveDialogJSON.Execute then
  begin
    FEditor.SaveToFile(SaveDialogJSON.FileName);
    LabelStat5.Text := 'Saved: ' + ExtractFileName(SaveDialogJSON.FileName);
  end;
end;

procedure TFormMain.MenuItemGraphClearClick(Sender: TObject);
begin
  FEditor.Clear;
end;

procedure TFormMain.MenuItemGraphValidateClick(Sender: TObject);
begin
  var Msgs := TStringList.Create;
  try
    if FEditor.ValidateGraphToStrings(Msgs) then
      ShowUIMessage(Self, 'Graph Validate', Msgs.Text)
    else
      ShowUIMessage(Self, 'Graph Validate', Msgs.Text);
  finally
    Msgs.Free;
  end;
end;

procedure TFormMain.Notification(AComponent: TComponent; Operation: TOperation);
begin
  if Operation = opRemove then
  begin
    if AComponent = FrameProgress then
      FrameProgress := nil;
    if AComponent = FJSONImportDialog then
    begin
      TThread.RemoveQueuedEvents(nil, FJSONImportDialog.Free);
      FJSONImportDialog := nil;
    end;
  end;
  inherited;
end;

procedure TFormMain.CloseJSONImportProgress;
begin
  TimerLoading.Enabled := False;
  var Progress := FrameProgress;
  FrameProgress := nil;
  var Dialog := FJSONImportDialog;
  FJSONImportDialog := nil;
  // Also handle a ShowInline exception before the dialog was registered.
  if (Dialog = nil) and (Progress <> nil) then
  begin
    var Parent := Progress.Parent;
    while Parent <> nil do
    begin
      if Parent is TFrameInnerDialog then
      begin
        Dialog := TFrameInnerDialog(Parent);
        Break;
      end;
      Parent := Parent.Parent;
    end;
  end;
  if Dialog <> nil then
  begin
    // The UI library queues Dialog.Free without an owner. Prevent a stale call
    // if this form is destroyed before that queue item is dispatched.
    TThread.RemoveQueuedEvents(nil, Dialog.Free);
    Dialog.FrameDialog.OnClose := nil;
  end;
  try
    Progress.Free;
  finally
    Dialog.Free;
  end;
end;

procedure TFormMain.JSONImportFinished(Sender: TObject; Success: Boolean; const ErrorMessage: string);
begin
  CloseJSONImportProgress;
  if Success then
  begin
    RefreshFromSelection;
    Log('JSON imported successfully', TLogKind.Succ);
  end
  else if ErrorMessage <> '' then
    Log('JSON import failed: ' + ErrorMessage, TLogKind.Error)
  else
    Log('JSON import cancelled', TLogKind.None);
end;

procedure TFormMain.MenuItemJSONLoadClick(Sender: TObject);
begin
  if OpenDialogJSON.Execute then
    ImportJSONFile(OpenDialogJSON.FileName);
end;

procedure TFormMain.ImportJSONFile(const FileName: string);
begin
  FJsonNodeEditor.CancelImportAndWait;
  CloseJSONImportProgress;
  FrameProgress := TFrameProgress.Create(Self);
  try
    var Proc: TProc<Integer> :=
      procedure(Res: Integer)
      begin
        if Res <> MR_AUTOCLOSE then
        begin
          if Assigned(FJsonNodeEditor) then
            FJsonNodeEditor.CancelImport;
          // Let the dialog finish its Close callback before it frees itself.
          TimerLoading.Enabled := False;
        end;
      end;
    FrameProgress.FreeNotification(Self);
    TWinUIDialog.ShowInline(Self, Proc, 'Loading...', FrameProgress, ['Cancel'], -1, 0, False);
    var Parent := FrameProgress.Parent;
    while Parent <> nil do
    begin
      if Parent is TFrameInnerDialog then
      begin
        FJSONImportDialog := TFrameInnerDialog(Parent);
        FJSONImportDialog.FreeNotification(Self);
        Break;
      end;
      Parent := Parent.Parent;
    end;
    TimerLoading.Enabled := True;
    FJsonNodeEditor.LoadFromFileAsync(FileName);
  except
    FJsonNodeEditor.CancelImportAndWait;
    CloseJSONImportProgress;
    raise;
  end;
end;

procedure TFormMain.MenuItemJSONSaveClick(Sender: TObject);
begin
  if SaveDialogJSON.Execute then
    FJsonNodeEditor.SaveToFile(SaveDialogJSON.FileName);
end;

procedure TFormMain.ChangeToolsTab(Sender: TObject);
begin
  if RadioButtonToolsHistory.IsChecked then
    TabControlTools.ActiveTab := TabItemHistory
  else if RadioButtonToolsLegend.IsChecked then
    TabControlTools.ActiveTab := TabItemLegend
  else if RadioButtonToolsAlign.IsChecked then
    TabControlTools.ActiveTab := TabItemAlign
  else if RadioButtonToolsLibrary.IsChecked then
    TabControlTools.ActiveTab := TabItemToolsLibrary
  else if RadioButtonToolsSettings.IsChecked then
    TabControlTools.ActiveTab := TabItemSettings;
end;

procedure TFormMain.CheckBoxCustomAccentChange(Sender: TObject);
begin
  if FUpdating > 0 then
    Exit;
  DoOnSettingChange;
end;

procedure TFormMain.CheckBoxCustomTitleChange(Sender: TObject);
begin
  HideTitleBar := CheckBoxCustomTitle.IsChecked;
end;

procedure TFormMain.CheckBoxSnapToGridChange(Sender: TObject);
begin
  FEditor.SnapToGrid := CheckBoxSnapToGrid.IsChecked;
  FEditor.SnapToNodes := CheckBoxSnapToNodes.IsChecked;
  FEditor.ShowFrameTime := CheckBoxShowFrameTime.IsChecked;
  FEditor.ShowGrid := CheckBoxShowGrid.IsChecked;
  FEditor.ShowAxes := CheckBoxShowAxes.IsChecked;
  FEditor.ShowSnapGuides := CheckBoxShowSnapGuides.IsChecked;
  FEditor.LockedAll := CheckBoxLockedAll.IsChecked;
  FEditor.LinkGradient := CheckBoxLinkGradient.IsChecked;
  FEditor.LinksOverNodes := CheckBoxLinksOverNodes.IsChecked;
  FEditor.PanAnimation := CheckBoxPanAnimation.IsChecked;
  LayoutDebug.Visible := CheckBoxDebugControls.IsChecked;
  if LayoutDebug.Visible then
    LayoutRender.Margins.Top := 48
  else
    LayoutRender.Margins.Top := 1;
  UpdateStatus;
end;

procedure TFormMain.OnSelectionChanged(Sender: TObject);
begin
  RefreshFromSelection;
end;

procedure TFormMain.ClearAllSections;
begin
  FNodeUpdating := True;
  try
    LabelNoData.Parent := nil;
    while VertScrollBoxProps.Content.ControlsCount > 0 do
      VertScrollBoxProps.Content.Controls[0].Free;
    LabelNoData.Parent := VertScrollBoxProps;
    LayoutNodeData.Height := VertScrollBoxProps.ContentBounds.Height + 50;
    LabelNodeType.Text := 'Node (no selection)';
    EditNodeTitle.Text := '';
    SpinBoxNodeX.Value := 0;
    SpinBoxNodeY.Value := 0;
    SpinBoxNodeWidth.Value := 0;
    SpinBoxNodeHeight.Value := 0;
    ComboColorBoxNodeHeadColor.Color := TAlphaColors.Null;
    CheckBoxNodeCollapsed.IsChecked := False;
    MemoNodeComment.Text := '';
    ButtonNodeApply.Enabled := False;
    PanelInspector.Enabled := False;
    ButtonNodeRevert.Enabled := False;
  finally
    FNodeUpdating := False;
  end;
end;

procedure TFormMain.ComboBoxVisualLinkTypeChange(Sender: TObject);
begin
  FEditor.LinkVisualType := TLinkVisualType(ComboBoxVisualLinkType.ItemIndex);
end;

procedure TFormMain.ComboColorBoxAccentColorChange(Sender: TObject);
begin
  if FUpdating > 0 then
    Exit;
  BeginUpdate;
  CheckBoxCustomAccent.IsChecked := True;
  EndUpdate;
  DoOnSettingChange;
end;

procedure TFormMain.ComboColorBoxThemeGradient1Change(Sender: TObject);
begin
  Fill.Kind := TBrushKind.Gradient;
  Fill.Gradient.Color := ComboColorBoxThemeGradient1.Color;
  Fill.Gradient.Color1 := ComboColorBoxThemeGradient2.Color;
end;

procedure TFormMain.RefreshFromSelection;
begin
  UpdateStatus;
  if (FEditor = nil) or (FEditor.SelectedNodeCount <> 1) then
  begin
    ClearAllSections;
    if FEditor.SelectedNodeCount > 1 then
      LabelNodeType.Text := 'Node (multiple)';
    Exit;
  end;

  var N := FEditor.GetSelectedNode(0);
  if N = nil then
  begin
    ClearAllSections;
    Exit;
  end;

  FNodeUpdating := True;
  try
    ClearAllSections;
    LabelNoData.Parent := nil;

    // Info
    LabelNodeType.Text := Format('Node (%s)', [N.NodeType]);

    // Basic
    EditNodeTitle.Text := N.Title;
    SpinBoxNodeX.Value := N.X;
    SpinBoxNodeY.Value := N.Y;
    SpinBoxNodeWidth.Value := N.Width;
    SpinBoxNodeHeight.Value := N.Height;

    // Visual
    ComboColorBoxNodeHeadColor.Color := N.HeaderColor;
    CheckBoxNodeCollapsed.IsChecked := N.Collapsed;

    // Comment
    MemoNodeComment.Text := N.CommentText;

    // Values
    if N.ValueCount > 0 then
    begin
      for var i := 0 to N.ValueCount - 1 do
      begin
        var V := N.GetValue(i);
        if V = nil then
          Continue;

        case V.Kind of
          TNodeValueKind.Float:
            begin
              var Frame := TFrameInspectorItemFloat.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              Frame.Value := V.FloatValue;
              if V.IsHaveMinMax then
              begin
                Frame.Min := V.Min;
                Frame.Max := V.Max;
              end;
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.Integer:
            begin
              var Frame := TFrameInspectorItemInt.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              Frame.Value := V.IntegerValue;
              if V.IsHaveMinMax then
              begin
                Frame.Min := V.Min;
                Frame.Max := V.Max;
              end;
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.string:
            begin
              var Frame := TFrameInspectorItemText.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              Frame.Value := V.StringValue;
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.Point:
            begin
              var Frame := TFrameInspectorItemPoint.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              if V.IsHaveMinMax then
              begin
                Frame.Min := V.Min;
                Frame.Max := V.Max;
              end;
              Frame.Value := TValue.From<TPointF>(V.PointValue);
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.Color:
            begin
              var Frame := TFrameInspectorItemColor.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              Frame.Value := V.ColorValue;
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.Boolean:
            begin
              var Frame := TFrameInspectorItemBool.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              Frame.Value := V.BooleanValue;
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.JSON:
            begin
              var Frame := TFrameInspectorItemMemo.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              Frame.Value := V.JSONValue;
              VertScrollBoxProps.AddObject(Frame);
            end;
          TNodeValueKind.Bitmap:
            begin
              var Frame := TFrameInspectorItemBitmap.Create(VertScrollBoxProps);
              Frame.Position.Y := 100000;
              Frame.Align := TAlignLayout.Top;
              Frame.PropName := V.Name;
              if Assigned(V.BitmapValue) and not V.BitmapValue.GetIsEmpty then
                Frame.Value := TValue.From<TBitmap>(V.BitmapValue.GetBitmap)
              else
                Frame.Value := TValue.From<TBitmap>(nil);
              VertScrollBoxProps.AddObject(Frame);
            end;
        end;
      end;
    end;

    if VertScrollBoxProps.Content.ControlsCount <= 0 then
      LabelNoData.Parent := VertScrollBoxProps;
    LayoutNodeData.Height := VertScrollBoxProps.ContentBounds.Height + 50;
    PanelInspector.Enabled := True;
    ButtonNodeApply.Enabled := True;
    ButtonNodeRevert.Enabled := True;
  finally
    FNodeUpdating := False;
  end;
end;

procedure TFormMain.OnNodeChanged(Sender: TObject; ANode: TCustomNode);
begin
  RefreshFromSelection;
end;

procedure TFormMain.OnUpdatedStatus(Sender: TObject);
begin
  UpdateStatus;
end;

procedure TFormMain.OnEditorCompatibleNodeRequest(Sender: TObject; ASourcePin: TNodePin; const Position: TPointF);
begin
  if not FEditor.Graph.IsPinAvailable(ASourcePin) then
    Exit;
  FAppendSourcePinId := ASourcePin.Id;
  FAppendPosition := Position;
  TThread.RemoveQueuedEvents(nil, ShowCompatibleNodeSearch);
  TThread.ForceQueue(nil, ShowCompatibleNodeSearch);
end;

procedure TFormMain.ShowCompatibleNodeSearch;
begin
  var Position := FAppendPosition;
  var SourcePinId := FAppendSourcePinId;
  FindNode(Position, SourcePinId);
end;

procedure TFormMain.FindNode(const Position: TPointF; const SourcePinId: string);
begin
  var Source := FEditor.Graph.FindPinById(SourcePinId);
  if not FEditor.Graph.IsPinAvailable(Source) then
    Exit;
  var Form := TFormNodeEditorSearch.CreateSearch(Self, FEditor.Graph.Registry);
  try
    Form.Left := Screen.MousePos.Round.X;
    Form.Top := Screen.MousePos.Round.Y;
    Form.FilterForPin(FEditor.Graph, Source);
    if (Form.ShowModal = mrOk) and (Form.SelectedNodeType <> '') then
      FEditor.Controller.CreateNodeForLinkPin(Form.SelectedNodeType, SourcePinId, Position);
  finally
    Form.Free;
  end;
end;

procedure TFormMain.OnEditorExecutionFinished(Sender: TObject; Success: boolean; const ErrorMessage: string);
begin
  UpdateStatus;

  if Success then
  begin
    var S := '';
    if Assigned(FEditor.Debugger) and Assigned(FEditor.ExecutionContext) then
      S := FEditor.ExecutionContext.GetVariableStr('primes', '');

    if S <> '' then
      Log('Execution finished. Collected: ' + S, TLogKind.None)
    else
      Log('Execution finished successfully', TLogKind.Succ);
  end
  else
    Log('Failed: ' + ErrorMessage, TLogKind.Error);
  Log('Elapsed time: ' + FEditor.ExecutionLastTimeElapsed.ToString, TLogKind.None);
end;

procedure TFormMain.OnEditorExecutionNodeChanged(Sender: TObject; ANode: TExecutableNode);
begin
  UpdateStatus;
  if ANode <> nil then
    Log('Info: ' + GetNodeRuntimeInfo(ANode), TLogKind.None);
end;

procedure TFormMain.OnEditorExecutionStateChanged(Sender: TObject);
begin
  RefreshDebugStack;
  UpdateStatus;
end;

procedure TFormMain.OnHistoryChanged(Sender: TObject);
begin
  //UpdateStatus;
  var SelectedId := '';
  if Assigned(ListBoxExecutedCommands.Selected) then
    SelectedId := ListBoxExecutedCommands.Selected.TagString;

  ButtonUndo.Enabled := FEditor.Controller.CanUndo;
  ButtonRedo.Enabled := FEditor.Controller.CanRedo;

  ListBoxExecutedCommands.BeginUpdate;
  try
    ListBoxExecutedCommands.Clear;
    for var Item in FEditor.Graph.UndoStack do
    begin
      var ListItem := TListBoxItem.Create(ListBoxExecutedCommands);
      ListItem.Text := Item.Description;
      ListItem.TagString := Item.Id;
      ListItem.ItemData.Detail := FormatDateTime('hh:nn:ss', Item.TimeStamp);
      ListBoxExecutedCommands.InsertObject(0, ListItem);
    end;
    if ListBoxExecutedCommands.Count > 0 then
      ListBoxExecutedCommands.ListItems[0].StylesData['current.Visible'] := True;
    for var i := FEditor.Graph.RedoStack.Count - 1 downto 0 do
    begin
      var Item := FEditor.Graph.RedoStack[i];
      var ListItem := TListBoxItem.Create(ListBoxExecutedCommands);
      ListItem.Text := Item.Description;
      ListItem.TagString := Item.Id;
      ListItem.ItemData.Detail := FormatDateTime('hh:nn:ss', Item.TimeStamp);
      ListItem.Opacity := 0.5;
      ListBoxExecutedCommands.InsertObject(0, ListItem);
    end;
  finally
    ListBoxExecutedCommands.EndUpdate;
  end;

  if not SelectedId.IsEmpty then
    for var i := 0 to ListBoxExecutedCommands.Count - 1 do
      if ListBoxExecutedCommands.ListItems[i].TagString = SelectedId then
      begin
        ListBoxExecutedCommands.ListItems[i].IsSelected := True;
        Break;
      end;
end;

procedure TFormMain.PaintRects(const UpdateRects: array of TRectF);
begin
  RectangleNav.Fill.Bitmap.Bitmap.SetSize(RectangleNav.Size.Size.Round);
  FEditor.RenderNavigator(RectangleNav.Fill.Bitmap.Bitmap);
  inherited;
end;

procedure TFormMain.DoOnSettingChange;
begin       //FF2C4361 - FF0B1E39
  if CheckBoxCustomAccent.IsChecked then
    OverAccentColor := ComboColorBoxAccentColor.Color
  else
    OverAccentColor := SystemAccentColor;

  // Override theme color
  case OverTheme of
    0:
      ThemeKind := TSystemThemeKind.Unspecified;
    1:
      ThemeKind := TSystemThemeKind.Light;
    2:
      ThemeKind := TSystemThemeKind.Dark;
  end;

  // Set stylebook and color for theme
  if IsDark then
  begin
    // Set accent color for stylebook
    ChangeStyleBookColor(StyleBookWinUI3, OverAccentColor);
    StyleBook := StyleBookWinUI3;
    FEditor.GridColor := $22E0E0E0;
    FEditor.HighlightColor := $FFFFD740;
  end
  else
  begin
    // Set accent color for stylebook
    ChangeStyleBookColor(StyleBookWinUI3Light, OverAccentColor);
    StyleBook := StyleBookWinUI3Light;
    FEditor.GridColor := $222C2C2C;
    FEditor.HighlightColor := $FF857021;
  end;

  inherited;
  if IsDark then
  begin
    //Fill.Kind := TBrushKind.None;
    Fill.Kind := TBrushKind.Gradient;
    Fill.Gradient.Color := $FF2C4361;
    Fill.Gradient.Color1 := $FF0B1E39;
  end;
  TMessageManager.DefaultManager.SendMessage(Self, TStyleChangedMessage.Create(StyleBook, Self), True);
  TMessageManager.DefaultManager.SendMessage(Self, TInternalSettingChangedMessage.Create(StyleBook, Self), True);
end;

procedure TFormMain.PopupBoxStyleChange(Sender: TObject);
begin
  // Set window type
  case PopupBoxStyle.ItemIndex of
    0: // mica
      SystemBackdropType := TWindowBackdropType.Mica;
    1: // tabbed
      SystemBackdropType := TWindowBackdropType.Tabbed;
    2: // acrilyc
      SystemBackdropType := TWindowBackdropType.Acrylic;
    3: // none
      begin
        SystemBackdropType := TWindowBackdropType.Disable;
        Fill.Kind := TBrushKind.None;
      end;
  end;
  UpdateSystemBackdropType;
end;

procedure TFormMain.UpdateStatus;
var
  SelStr: string;
begin
  if FEditor.SelectedNodeCount > 1 then
    SelStr := Format('Selected: %d nodes', [FEditor.SelectedNodeCount])
  else if FEditor.SelectedNodeCount = 1 then
    SelStr := 'Selected: ' + FEditor.GetSelectedNode(0).Title
  else if FEditor.SelectedLinkCount = 1 then
    SelStr := 'Selected: 1 link'
  else if FEditor.SelectedLinkCount > 0 then
    SelStr := Format('Selected: %d links', [FEditor.SelectedLinkCount])
  else if FEditor.SelectedPinCount = 1 then
    SelStr := 'Selected: 1 pin'
  else if FEditor.SelectedPinCount > 0 then
    SelStr := Format('Selected: %d pins', [FEditor.SelectedPinCount])
  else
    SelStr := 'No selection';

  var IsRunning := FEditor.IsExecutionRunning;
  var IsPaused := FEditor.IsExecutionPaused;
                          {
  actRun.Enabled := not IsRunning or IsPaused;
  actPause.Enabled := IsRunning and not IsPaused;
  actStop.Enabled := IsRunning or IsPaused;
  actStepInto.Enabled := IsPaused;
  actStepOver.Enabled := IsPaused;
  actContinue.Enabled := IsPaused;

  actToggleBreakpoint.Enabled := FEditor.SelectedNodeCount > 0;
  actClearBreakpoints.Enabled := True; }
  LabelStat1.Text := (if IsRunning then 'RUNNING' else if IsPaused then 'PAUSED' else 'STOPPED') + ' | ' + SelStr;
  ButtonDebugPause.Enabled := IsRunning;
  ButtonDebugContinue.Enabled := IsPaused;
  ButtonDebugStepInto.Enabled := IsPaused;
  ButtonDebugStepOver.Enabled := IsPaused;
  ButtonDebugStop.Enabled := IsRunning or IsPaused;
  LabelStat2.Text := Format('Nodes: %d | Links: %d', [FEditor.Graph.Nodes.Count, FEditor.Graph.Links.Count]);
  LabelStat3.Text := Format('Zoom: %.0f%%', [FEditor.Zoom * 100]);
  ButtonZoom.Text := Format('%.0f%%', [FEditor.Zoom * 100]);
  LabelStat4.Text :=
    'Snap: ' + (if FEditor.SnapToGrid then 'ON' else 'OFF') +
    '  Grid: ' + IntToStr(FEditor.GridSize);
end;

initialization
  ReportMemoryLeaksOnShutdown := True;

end.

