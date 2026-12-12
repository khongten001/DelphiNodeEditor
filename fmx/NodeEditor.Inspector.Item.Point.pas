unit NodeEditor.Inspector.Item.Point;

interface

uses
  System.Classes, System.Types, System.Rtti, FMX.Types, FMX.Controls,
  FMX.Forms, FMX.StdCtrls, FMX.Layouts, FMX.Controls.Presentation,
  FMX.Edit, FMX.EditBox, FMX.SpinBox, FMX.Menus, FMX.Edit.Style.New,
  NodeEditor.Inspector.Item;

type
  TFrameInspectorItemPoint = class(TFrameInspectorItem)
    LayoutX: TLayout;
    LayoutY: TLayout;
    LabelX: TLabel;
    LabelY: TLabel;
    SpinBoxX: TSpinBox;
    SpinBoxY: TSpinBox;
    PopupMenu1: TPopupMenu;
    procedure CoordinateChangeTracking(Sender: TObject);
  private
    FUpdating: Boolean;
  protected
    function GetValue: TValue; override;
    procedure SetValue(const Value: TValue); override;
    procedure SetMin(const Value: Double); override;
    procedure SetMax(const Value: Double); override;
  end;

implementation

{$R *.fmx}

function TFrameInspectorItemPoint.GetValue: TValue;
begin
  Result := TValue.From<TPointF>(TPointF.Create(SpinBoxX.Value, SpinBoxY.Value));
end;

procedure TFrameInspectorItemPoint.SetValue(const Value: TValue);
begin
  var Point := Value.AsType<TPointF>;
  FUpdating := True;
  try
    SpinBoxX.Value := Point.X;
    SpinBoxY.Value := Point.Y;
    FChanged := False;
  finally
    FUpdating := False;
  end;
end;

procedure TFrameInspectorItemPoint.SetMin(const Value: Double);
begin
  inherited;
  SpinBoxX.Min := Value;
  SpinBoxY.Min := Value;
end;

procedure TFrameInspectorItemPoint.SetMax(const Value: Double);
begin
  inherited;
  SpinBoxX.Max := Value;
  SpinBoxY.Max := Value;
end;

procedure TFrameInspectorItemPoint.CoordinateChangeTracking(Sender: TObject);
begin
  if not FUpdating then
    FChanged := True;
end;

end.
