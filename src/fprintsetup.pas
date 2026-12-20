unit fPrintSetup;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ButtonPanel,
  SpinEx, uOSForms, uFluentTheme, uFluentStyle, uGlobs;

type

  { TfrmPrintSetup }

  TfrmPrintSetup = class(TModalForm)
    ButtonPanel: TButtonPanel;
    gbMargins: TGroupBox;
    lblLeft: TLabel;
    lblRight: TLabel;
    lblTop: TLabel;
    lblBottom: TLabel;
    seeLeft: TFloatSpinEditEx;
    seeRight: TFloatSpinEditEx;
    seeTop: TFloatSpinEditEx;
    seeBottom: TFloatSpinEditEx;
    procedure FormCloseQuery(Sender: TObject; var CanClose: boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private

  public

  end;

implementation

{$R *.lfm}

uses
  LCLType, uGlobs;

{ TfrmPrintSetup }

procedure TfrmPrintSetup.FormCloseQuery(Sender: TObject; var CanClose: boolean);
begin
  if ModalResult = mrOK then
  begin
    gPrintMargins.Left:= Round(seeLeft.Value * 10);
    gPrintMargins.Top:= Round(seeTop.Value * 10);
    gPrintMargins.Right:= Round(seeRight.Value * 10);
    gPrintMargins.Bottom:= Round(seeBottom.Value * 10);
  end;
end;

procedure TfrmPrintSetup.FormCreate(Sender: TObject);
  procedure ApplyFluentPrintTheme(AControl: TControl);
  var
    I: Integer;
  begin
    if AControl is TGroupBox then
    begin
      TGroupBox(AControl).ParentColor:= False;
      TGroupBox(AControl).Color:= FluentCurrentPalette.Background;
      TGroupBox(AControl).ParentFont:= False;
      FluentApplyFont(TGroupBox(AControl).Font, ffrSecondary);
      TGroupBox(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TLabel then
    begin
      TLabel(AControl).ParentFont:= False;
      FluentApplyFont(TLabel(AControl).Font, ffrSecondary);
      TLabel(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TFloatSpinEditEx then
    begin
      TFloatSpinEditEx(AControl).ParentColor:= False;
      TFloatSpinEditEx(AControl).Color:= FluentCurrentPalette.Button;
      TFloatSpinEditEx(AControl).ParentFont:= False;
      FluentApplyFont(TFloatSpinEditEx(AControl).Font, ffrSecondary);
      TFloatSpinEditEx(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TButton then
    begin
      TButton(AControl).ParentFont:= False;
      FluentApplyFont(TButton(AControl).Font, ffrSecondary);
      TButton(AControl).Font.Color:= FluentCurrentPalette.Text;
      TButton(AControl).Color:= FluentCurrentPalette.Button;
    end;
    if AControl is TWinControl then
      for I:= 0 to TWinControl(AControl).ControlCount - 1 do
        ApplyFluentPrintTheme(TWinControl(AControl).Controls[I]);
  end;
begin
  seeLeft.Value:= gPrintMargins.Left / 10;
  seeTop.Value:= gPrintMargins.Top / 10;
  seeRight.Value:= gPrintMargins.Right / 10;
  seeBottom.Value:= gPrintMargins.Bottom / 10;
  if gFluentStyleEnabled then
  begin
    ParentColor:= False;
    Color:= FluentCurrentPalette.Background;
    ApplyFluentPrintTheme(Self);
  end;
end;

procedure TfrmPrintSetup.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_ESCAPE then ModalResult:= mrCancel;
end;

end.

