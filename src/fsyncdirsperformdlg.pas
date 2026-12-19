unit fSyncDirsPerformDlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls, ButtonPanel;

type

  { TfrmSyncDirsPerformDlg }

  TfrmSyncDirsPerformDlg = class(TForm)
    Bevel1: TBevel;
    ButtonPanel1: TButtonPanel;
    chkDeleteLeftAllEmptyDirs: TCheckBox;
    chkDeleteLeft: TCheckBox;
    chkDeleteRightAllEmptyDirs: TCheckBox;
    chkDeleteRight: TCheckBox;
    chkConfirmOverwrites: TCheckBox;
    chkLeftToRight: TCheckBox;
    chkRightToLeft: TCheckBox;
    chkVerify: TCheckBox;
    edRightPath: TEdit;
    edLeftPath: TEdit;
    procedure FormCreate(Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

var
  frmSyncDirsPerformDlg: TfrmSyncDirsPerformDlg;

implementation

{$R *.lfm}

uses
  uGlobs;

procedure TfrmSyncDirsPerformDlg.FormCreate(Sender: TObject);
begin
  if not Assigned(gColors.FilePanel) then Exit;
  Color := gColors.FilePanel^.BackColor;
  Font.Color := gColors.FilePanel^.ForeColor;
  edRightPath.Color := gColors.FilePanel^.BackColor;
  edRightPath.Font.Color := gColors.FilePanel^.ForeColor;
  edLeftPath.Color := gColors.FilePanel^.BackColor;
  edLeftPath.Font.Color := gColors.FilePanel^.ForeColor;
  ButtonPanel1.Color := gColors.FilePanel^.BackColor;
end;

end.

