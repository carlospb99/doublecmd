unit fSyncDirsSelectPropertiesDlg;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons, ButtonPanel,
  fSelectFileProperties, LMessages, uGlobs, uFluentTheme, uFluentStyle;

type

  { TfrmSyncDirsSelectPropertiesDlg }

  TfrmSyncDirsSelectPropertiesDlg = class(TForm)
    ButtonPanel1: TButtonPanel;
    frmProperties: TfrmSelectFileProperties;
    lblLabel: TLabel;
    procedure FormCreate(Sender: TObject);
  private
    procedure ApplyFluentSyncPropertiesTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  end;

implementation

{$R *.lfm}

procedure TfrmSyncDirsSelectPropertiesDlg.ApplyFluentSyncPropertiesTheme(AControl: TControl);
var
  ChildIndex: Integer;
begin
  if AControl is TPanel then
  begin
    TPanel(AControl).ParentColor := False;
    TPanel(AControl).Color := FluentCurrentPalette.Background;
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
      ApplyFluentSyncPropertiesTheme(TWinControl(AControl).Controls[ChildIndex]);
end;

procedure TfrmSyncDirsSelectPropertiesDlg.FormCreate(Sender: TObject);
begin
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentSyncPropertiesTheme(Self);
  end;
end;

procedure TfrmSyncDirsSelectPropertiesDlg.CMThemeChanged(var Message: TLMessage);
begin
  inherited;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentSyncPropertiesTheme(Self);
  end;
end;

end.

