unit fSetFilePropertiesAdvLoad;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ButtonPanel, fSelectFileProperties;

type

  { TfrmSetFilePropertiesAdvLoad }

  TfrmSetFilePropertiesAdvLoad = class(TForm)
    ButtonPanel1: TButtonPanel;
    frmProperties: TfrmSelectFileProperties;
    gbLoadAttributes: TGroupBox;
    rgLoadFrom: TRadioGroup;
    procedure FormCreate(Sender: TObject);
  end;

var
  frmSetFilePropertiesAdvLoad: TfrmSetFilePropertiesAdvLoad;

implementation

{$R *.lfm}

uses
  uGlobs;

procedure TfrmSetFilePropertiesAdvLoad.FormCreate(Sender: TObject);
begin
  if not Assigned(gColors.FilePanel) then Exit;
  Color := gColors.FilePanel^.BackColor;
  Font.Color := gColors.FilePanel^.ForeColor;
  rgLoadFrom.Color := gColors.FilePanel^.BackColor;
  rgLoadFrom.Font.Color := gColors.FilePanel^.ForeColor;
  gbLoadAttributes.Color := gColors.FilePanel^.BackColor;
  gbLoadAttributes.Font.Color := gColors.FilePanel^.ForeColor;
  ButtonPanel1.Color := gColors.FilePanel^.BackColor;
end;

end.

