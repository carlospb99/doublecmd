unit fSetFilePropertiesAdvLoad;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, StdCtrls,
  ButtonPanel, Buttons, fSelectFileProperties, LMessages;

type

  { TfrmSetFilePropertiesAdvLoad }

  TfrmSetFilePropertiesAdvLoad = class(TForm)
    ButtonPanel1: TButtonPanel;
    frmProperties: TfrmSelectFileProperties;
    gbLoadAttributes: TGroupBox;
    rgLoadFrom: TRadioGroup;
    procedure FormCreate(Sender: TObject);
  private
    procedure ApplyFluentLoadTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  end;

var
  frmSetFilePropertiesAdvLoad: TfrmSetFilePropertiesAdvLoad;

implementation

{$R *.lfm}

uses
  uFluentTheme, uFluentStyle, uGlobs;

procedure TfrmSetFilePropertiesAdvLoad.ApplyFluentLoadTheme(AControl: TControl);
  var
    ChildIndex: Integer;
  begin
    if AControl is TPanel then
    begin
      TPanel(AControl).ParentColor := False;
      TPanel(AControl).Color := FluentCurrentPalette.Background;
    end
    else if AControl is TGroupBox then
    begin
      TGroupBox(AControl).ParentColor := False;
      TGroupBox(AControl).Color := FluentCurrentPalette.Background;
      TGroupBox(AControl).ParentFont := False;
      FluentApplyFont(TGroupBox(AControl).Font, ffrSecondary);
      TGroupBox(AControl).Font.Color := FluentCurrentPalette.Text;
    end
    else if AControl is TRadioGroup then
    begin
      TRadioGroup(AControl).ParentColor := False;
      TRadioGroup(AControl).Color := FluentCurrentPalette.Background;
      TRadioGroup(AControl).ParentFont := False;
      FluentApplyFont(TRadioGroup(AControl).Font, ffrSecondary);
      TRadioGroup(AControl).Font.Color := FluentCurrentPalette.Text;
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
        ApplyFluentLoadTheme(TWinControl(AControl).Controls[ChildIndex]);
  end;

procedure TfrmSetFilePropertiesAdvLoad.FormCreate(Sender: TObject);
begin
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentLoadTheme(Self);
  end;
end;

procedure TfrmSetFilePropertiesAdvLoad.CMThemeChanged(var Message: TLMessage);
begin
  inherited;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentLoadTheme(Self);
  end;
end;


end.

