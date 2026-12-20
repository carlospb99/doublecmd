unit uFluentPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, ExtCtrls, LCLIntf, uGlobs, uFluentTheme, uFluentStyle
  {$IF DEFINED(DARKWIN)}, uDarkStyle {$ENDIF};

type
  TFluentPanel = class(TPanel)
  private
    FFluentActive: Boolean;
    procedure SetFluentActive(AValue: Boolean);
  protected
    procedure Paint; override;
  public
    property FluentActive: Boolean read FFluentActive write SetFluentActive;
  end;

implementation

procedure TFluentPanel.SetFluentActive(AValue: Boolean);
begin
  if FFluentActive = AValue then Exit;
  FFluentActive := AValue;
  Invalidate;
end;

procedure TFluentPanel.Paint;
var
  FluentColors: TFluentPalette;
  BorderColor: TColor;
begin
  if not gFluentStyleEnabled then
  begin
    inherited Paint;
    Exit;
  end;

  {$IF DEFINED(DARKWIN)}
  if DarkStyle then
    FluentColors := FluentPalette(ftmDark)
  else
    FluentColors := FluentPalette(ftmLight);
  {$ELSE}
  FluentColors := FluentPalette(ftmLight);
  {$ENDIF}

  if Color <> FluentColors.Panel then
    Color := FluentColors.Panel;

  inherited Paint;

  if FFluentActive then
    BorderColor := FluentColors.Accent
  else
    BorderColor := FluentColors.Border;

  FluentDrawRoundedSurface(Canvas, Rect(0, 0, ClientWidth - 1, ClientHeight - 1),
    FluentColors.Panel, BorderColor, FluentScaleX(10), FluentScaleY(10),
    FluentScaleX(1));
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
