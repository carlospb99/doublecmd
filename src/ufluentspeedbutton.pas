unit uFluentSpeedButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Controls, Buttons, Graphics,
  uFluentTheme, uFluentStyle, uFluentRenderer;

type
  TFluentSpeedButton = class(TSpeedButton)
  private
    FFluentActive: Boolean;
    FHover: Boolean;
    FPressed: Boolean;
    procedure SetFluentActive(AValue: Boolean);
  protected
    procedure Paint; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    property FluentActive: Boolean read FFluentActive write SetFluentActive;
  end;

implementation

procedure TFluentSpeedButton.SetFluentActive(AValue: Boolean);
begin
  if FFluentActive = AValue then Exit;
  FFluentActive := AValue;
  Invalidate;
end;

procedure TFluentSpeedButton.MouseEnter;
begin
  inherited MouseEnter;
  FHover := True;
  Invalidate;
end;

procedure TFluentSpeedButton.MouseLeave;
begin
  inherited MouseLeave;
  FHover := False;
  FPressed := False;
  Invalidate;
end;

procedure TFluentSpeedButton.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    FPressed := True;
    Invalidate;
  end;
end;

procedure TFluentSpeedButton.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FPressed := False;
  Invalidate;
end;

procedure TFluentSpeedButton.Paint;
var
  Palette: TFluentPalette;
  Metrics: TFluentMetrics;
  SurfaceColor, TextColor: TColor;
  CaptionText: String;
  TextWidth, GlyphWidth, Gap, ContentWidth: Integer;
  ContentLeft, TextTop, GlyphTop: Integer;
  ButtonRect: TRect;
begin
  if not FFluentActive then
  begin
    inherited Paint;
    Exit;
  end;

  Palette := FluentCurrentPalette;
  Metrics := FluentMetrics;
  if not Enabled then
  begin
    SurfaceColor := Palette.BackgroundSecondary;
    TextColor := Palette.SecondaryText;
  end
  else if FPressed or Down then
  begin
    SurfaceColor := Palette.Selection;
    TextColor := Palette.Text;
  end
  else if FHover then
  begin
    SurfaceColor := Palette.Hover;
    TextColor := Palette.Text;
  end
  else
  begin
    SurfaceColor := Palette.Button;
    TextColor := Palette.Text;
  end;

  ButtonRect := Rect(0, 0, ClientWidth, ClientHeight);
  FluentDrawRoundedSurface(Canvas, ButtonRect, SurfaceColor, Palette.Border,
    Metrics.FunctionButtonRadius, Metrics.BorderWidth);

  CaptionText := StringReplace(Caption, '&', '', [rfReplaceAll]);
  Canvas.Font.Assign(Font);
  Canvas.Font.Color := TextColor;
  TextWidth := Canvas.TextWidth(CaptionText);
  GlyphWidth := 0;
  if not Glyph.Empty then
    GlyphWidth := Glyph.Width;
  Gap := 0;
  if (GlyphWidth > 0) and (TextWidth > 0) then
    Gap := Metrics.FunctionButtonIconLabelGap;
  ContentWidth := GlyphWidth + Gap + TextWidth;
  ContentLeft := (ClientWidth - ContentWidth) div 2;

  if GlyphWidth > 0 then
  begin
    GlyphTop := (ClientHeight - Glyph.Height) div 2;
    if Enabled then
      Canvas.Draw(ContentLeft, GlyphTop, Glyph)
    else
      Canvas.Draw(ContentLeft, GlyphTop, Glyph);
  end;

  TextTop := (ClientHeight - Canvas.TextHeight(CaptionText)) div 2;
  Canvas.Brush.Style := bsClear;
  Canvas.TextOut(ContentLeft + GlyphWidth + Gap, TextTop, CaptionText);
  Canvas.Brush.Style := bsSolid;
end;

initialization
  RegisterClass(TFluentSpeedButton);

finalization
  UnRegisterClass(TFluentSpeedButton);

end.
