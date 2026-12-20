unit uFluentPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, ExtCtrls, LCLIntf, Math, uGlobs, uFluentTheme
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
  OldStyle: TBrushStyle;
  OldWidth: Integer;
  FluentColors: TFluentPalette;
begin
  if gFluentStyleEnabled then
  begin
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
  end;

  inherited Paint;
  if not gFluentStyleEnabled then Exit;

  OldStyle := Canvas.Brush.Style;
  OldWidth := Canvas.Pen.Width;
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := Max(1, ScaleX(1, 96));
  if FFluentActive then
    Canvas.Pen.Color := FluentColors.Accent
  else
    Canvas.Pen.Color := FluentColors.Border;
  Canvas.RoundRect(0, 0, ClientWidth - 1, ClientHeight - 1,
                   ScaleX(10, 96), ScaleY(10, 96));
  Canvas.Brush.Style := OldStyle;
  Canvas.Pen.Width := OldWidth;
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
