unit fSyncDirsPerformDlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls, Buttons, ButtonPanel, LMessages, uGlobs, uFluentTheme, uFluentStyle;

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
    procedure ApplyFluentSyncPerformTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  private
    { private declarations }
  public
    { public declarations }
  end;

var
  frmSyncDirsPerformDlg: TfrmSyncDirsPerformDlg;

implementation

{$R *.lfm}

procedure TfrmSyncDirsPerformDlg.ApplyFluentSyncPerformTheme(AControl: TControl);
var
  ChildIndex: Integer;
begin
  if AControl is TPanel then
  begin
    TPanel(AControl).ParentColor := False;
    TPanel(AControl).Color := FluentCurrentPalette.Background;
  end
  else if AControl is TEdit then
  begin
    TEdit(AControl).ParentColor := False;
    TEdit(AControl).Color := FluentCurrentPalette.Button;
    TEdit(AControl).ParentFont := False;
    FluentApplyFont(TEdit(AControl).Font, ffrSecondary);
    TEdit(AControl).Font.Color := FluentCurrentPalette.Text;
  end
  else if AControl is TLabel then
  begin
    TLabel(AControl).ParentFont := False;
    FluentApplyFont(TLabel(AControl).Font, ffrSecondary);
    TLabel(AControl).Font.Color := FluentCurrentPalette.Text;
  end
  else if AControl is TCheckBox then
  begin
    TCheckBox(AControl).ParentFont := False;
    FluentApplyFont(TCheckBox(AControl).Font, ffrSecondary);
    TCheckBox(AControl).Font.Color := FluentCurrentPalette.Text;
  end
  else if AControl is TButton then
  begin
    TButton(AControl).ParentFont := False;
    FluentApplyFont(TButton(AControl).Font, ffrSecondary);
    TButton(AControl).Font.Color := FluentCurrentPalette.Text;
    TButton(AControl).Color := FluentCurrentPalette.Button;
  end
  else if AControl is TBitBtn then
  begin
    TBitBtn(AControl).ParentFont := False;
    FluentApplyFont(TBitBtn(AControl).Font, ffrSecondary);
    TBitBtn(AControl).Font.Color := FluentCurrentPalette.Text;
  end;
  if AControl is TWinControl then
    for ChildIndex := 0 to TWinControl(AControl).ControlCount - 1 do
      ApplyFluentSyncPerformTheme(TWinControl(AControl).Controls[ChildIndex]);
end;

procedure TfrmSyncDirsPerformDlg.FormCreate(Sender: TObject);
begin
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentSyncPerformTheme(Self);
  end;
end;

procedure TfrmSyncDirsPerformDlg.CMThemeChanged(var Message: TLMessage);
begin
  inherited;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentSyncPerformTheme(Self);
  end;
end;

end.
