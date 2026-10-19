unit NodeEditor.Inspector.Item.Bitmap;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  NodeEditor.Inspector.Item, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects,
  System.Rtti, FMX.MediaLibrary, System.Actions, FMX.ActnList, FMX.StdActns,
  FMX.MediaLibrary.Actions;

type
  TFrameInspectorItemBitmap = class(TFrameInspectorItem)
    ImageValue: TImage;
    ButtonChoose: TButton;
    OpenDialogImage: TOpenDialog;
    ActionList: TActionList;
    TakePhotoFromLibraryAction: TTakePhotoFromLibraryAction;
    procedure ButtonChooseClick(Sender: TObject);
    procedure TakePhotoFromLibraryActionDidFinishTaking(Image: TBitmap);
  protected
    function GetValue: TValue; override;
    procedure SetValue(const Value: TValue); override;
  public
    { Public declarations }
  end;

var
  FrameInspectorItemBitmap: TFrameInspectorItemBitmap;

implementation

{$R *.fmx}

{ TFrameInspectorItemBitmap }

procedure TFrameInspectorItemBitmap.ButtonChooseClick(Sender: TObject);
begin
  if OpenDialogImage.Execute then
  begin
    ImageValue.Bitmap.LoadFromFile(OpenDialogImage.FileName);
    FChanged := True;
  end
  else
    TakePhotoFromLibraryAction.Execute;
end;

function TFrameInspectorItemBitmap.GetValue: TValue;
begin
  Result := ImageValue.Bitmap;
end;

procedure TFrameInspectorItemBitmap.SetValue(const Value: TValue);
begin
  ImageValue.BeginUpdate;
  ImageValue.Bitmap.Assign(Value.AsType<TBitmap>);
  ImageValue.EndUpdate;
  FChanged := False;
end;

procedure TFrameInspectorItemBitmap.TakePhotoFromLibraryActionDidFinishTaking(Image: TBitmap);
begin
  ImageValue.Bitmap := Image;
  FChanged := True;
end;

end.

