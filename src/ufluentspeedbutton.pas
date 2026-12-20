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
    FFunctionKeyText: String;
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
    property FunctionKeyText: String read FFunctionKeyText write FFunctionKeyText;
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
  SurfaceColor, SurfaceBorderColor, TextColor: TColor;
  CaptionText: String;
  GlyphWidth, TextTop, GlyphTop, CaptionLeft: Integer;
  FunctionKeyLeft, FunctionKeyTop: Integer;
  ButtonRect: TRect;
  OldFont: TFont;
  OldBrushColor, OldPenColor: TColor;
  OldBrushStyle: TBrushStyle;
  OldPenStyle: TPenStyle;
  OldPenWidth: Integer;
begin
  if not FFluentActive then
  begin
    inherited Paint;
    Exit;
  end;

  Palette := FluentCurrentPalette;
  Metrics := FluentMetrics;
  SurfaceBorderColor := Palette.Border;
  if not Enabled then
  begin
    SurfaceColor := Palette.Panel;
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
    // The reference keeps function buttons transparent until interaction.
    SurfaceColor := Palette.Panel;
    TextColor := Palette.Text;
  end;

  OldFont := TFont.Create;
  OldBrushColor := Canvas.Brush.Color;
  OldBrushStyle := Canvas.Brush.Style;
  OldPenColor := Canvas.Pen.Color;
  OldPenStyle := Canvas.Pen.Style;
  OldPenWidth := Canvas.Pen.Width;
  try
    OldFont.Assign(Canvas.Font);
    ButtonRect := Rect(0, 0, ClientWidth, ClientHeight);
    FluentDrawRoundedSurface(Canvas, ButtonRect, SurfaceColor, SurfaceBorderColor,
      Metrics.FunctionButtonRadius, Metrics.FunctionButtonRadius,
      Metrics.BorderWidth);

    CaptionText := StringReplace(Caption, '&', '', [rfReplaceAll]);
    Canvas.Font.Assign(Font);
    Canvas.Font.Color := TextColor;
    GlyphWidth := 0;
    if not Glyph.Empty then
      GlyphWidth := Glyph.Width;

    // Keep the function-key label and action caption in fixed slots.
    if GlyphWidth > 0 then
    begin
      GlyphTop := (ClientHeight - Glyph.Height) div 2;
      Canvas.Draw(Margin, GlyphTop, Glyph);
    end;

    FunctionKeyLeft := Margin + GlyphWidth + Metrics.FunctionButtonIconLabelGap;
    if FFunctionKeyText <> '' then
    begin
      if Enabled then
        Canvas.Font.Color := Palette.Accent
      else
        Canvas.Font.Color := Palette.SecondaryText;
      FunctionKeyTop := (ClientHeight - Canvas.TextHeight(FFunctionKeyText)) div 2;
      Canvas.Brush.Style := bsClear;
      Canvas.TextOut(FunctionKeyLeft +
        (Metrics.FunctionKeyLabelWidth - Canvas.TextWidth(FFunctionKeyText)) div 2,
        FunctionKeyTop, FFunctionKeyText);
    end;

    CaptionLeft := FunctionKeyLeft + Metrics.FunctionKeyLabelWidth +
      Metrics.FunctionKeyLabelCaptionGap;
    Canvas.Font.Color := TextColor;
    TextTop := (ClientHeight - Canvas.TextHeight(CaptionText)) div 2;
    Canvas.Brush.Style := bsClear;
    Canvas.TextOut(CaptionLeft, TextTop, CaptionText);
  finally
    Canvas.Font.Assign(OldFont);
    Canvas.Brush.Color := OldBrushColor;
    Canvas.Brush.Style := OldBrushStyle;
    Canvas.Pen.Color := OldPenColor;
    Canvas.Pen.Style := OldPenStyle;
    Canvas.Pen.Width := OldPenWidth;
    OldFont.Free;
  end;
end;

initialization
  RegisterClass(TFluentSpeedButton);

finalization
  UnRegisterClass(TFluentSpeedButton);

end.
