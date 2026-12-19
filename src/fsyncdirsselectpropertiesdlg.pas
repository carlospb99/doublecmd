unit fSyncDirsSelectPropertiesDlg;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ButtonPanel,
  fSelectFileProperties;

type

  { TfrmSyncDirsSelectPropertiesDlg }

  TfrmSyncDirsSelectPropertiesDlg = class(TForm)
    ButtonPanel1: TButtonPanel;
    frmProperties: TfrmSelectFileProperties;
    lblLabel: TLabel;
    procedure FormCreate(Sender: TObject);
  end;

implementation

{$R *.lfm}

uses
  uGlobs;

procedure TfrmSyncDirsSelectPropertiesDlg.FormCreate(Sender: TObject);
begin
  if not Assigned(gColors.FilePanel) then Exit;
  Color := gColors.FilePanel^.BackColor;
  Font.Color := gColors.FilePanel^.ForeColor;
  ButtonPanel1.Color := gColors.FilePanel^.BackColor;
end;

end.

