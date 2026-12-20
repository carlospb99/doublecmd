unit uFluentThemeButton;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics, LCLType, Math,
  uFluentStyle, uFluentRenderer, uFluentTheme;

type
  TFluentThemeButton = class(TCustomControl)
  private
    FDark: Boolean;
    FHover: Boolean;
    FPressed: Boolean;
  protected
    procedure Paint; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure UpdateTheme;
  published
    property Align;
    property Anchors;
    property BorderSpacing;
    property Enabled;
    property Visible;
    property Hint;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property OnClick;
  end;

implementation

constructor TFluentThemeButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents];
  TabStop := True;
  Width := FluentMetrics.ThemeButtonWidth;
  Height := FluentMetrics.ToolbarHeight;
  Hint := 'Cambiar tema claro/oscuro';
  ShowHint := True;
  UpdateTheme;
end;

procedure TFluentThemeButton.UpdateTheme;
begin
  FDark := FluentCurrentThemeMode = ftmDark;
  Invalidate;
end;

procedure TFluentThemeButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
  if Enabled and (Key in [VK_RETURN, VK_SPACE]) then
  begin
    Key := 0;
    Click;
    Exit;
  end;
  inherited KeyDown(Key, Shift);
end;

procedure TFluentThemeButton.MouseEnter;
begin
  inherited MouseEnter;
  FHover := True;
  Invalidate;
end;

procedure TFluentThemeButton.MouseLeave;
begin
  inherited MouseLeave;
  FHover := False;
  FPressed := False;
  Invalidate;
end;

procedure TFluentThemeButton.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    FPressed := True;
    Invalidate;
  end;
end;

procedure TFluentThemeButton.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FPressed := False;
  Invalidate;
end;

procedure TFluentThemeButton.Paint;
var
  Metrics: TFluentMetrics;
  Palette: TFluentPalette;
  SurfaceColor, SurfaceBorderColor, IconColor: TColor;
  ButtonRect: TRect;
  CenterX, CenterY, Radius, I: Integer;
  OldPenColor, OldBrushColor: TColor;
  OldPenWidth: Integer;
  OldPenStyle: TPenStyle;
  OldBrushStyle: TBrushStyle;
begin
  Metrics := FluentMetrics;
  Palette := FluentCurrentPalette;
  OldPenColor := Canvas.Pen.Color;
  OldPenWidth := Canvas.Pen.Width;
  OldPenStyle := Canvas.Pen.Style;
  OldBrushColor := Canvas.Brush.Color;
  OldBrushStyle := Canvas.Brush.Style;

  try
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Palette.Background;
  Canvas.FillRect(ClientRect);

  if not Enabled then
  begin
    SurfaceColor := Palette.Background;
    SurfaceBorderColor := Palette.Background;
    IconColor := Palette.SecondaryText;
  end
  else
  begin
    IconColor := Palette.SecondaryText;
    if FPressed then
      SurfaceColor := Palette.Selection
    else if FHover then
      SurfaceColor := Palette.Hover
    else
      SurfaceColor := Palette.Background;
    // The reference theme toggle is borderless and transparent at rest.
    SurfaceBorderColor := SurfaceColor;
  end;
  ButtonRect := Rect((ClientWidth - Metrics.ThemeButtonWidth) div 2,
    (ClientHeight - Metrics.ThemeButtonHeight) div 2,
    (ClientWidth + Metrics.ThemeButtonWidth) div 2,
    (ClientHeight + Metrics.ThemeButtonHeight) div 2);
  FluentDrawRoundedSurface(Canvas, ButtonRect, SurfaceColor, SurfaceBorderColor,
    Metrics.ThemeButtonRadius, Metrics.ThemeButtonRadius, 0);

  if Focused and Enabled then
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := Palette.Accent;
    Canvas.Pen.Width := Max(1, Metrics.BorderWidth);
    Canvas.Pen.Style := psSolid;
    Canvas.Rectangle(ButtonRect);
  end;

  CenterX := (ButtonRect.Left + ButtonRect.Right) div 2;
  CenterY := (ButtonRect.Top + ButtonRect.Bottom) div 2;
  Radius := FluentScaleX(6);
  Canvas.Pen.Color := IconColor;
  Canvas.Pen.Width := FluentScaleX(1);
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := IconColor;

  if FDark then
  begin
    Canvas.Ellipse(CenterX - Radius, CenterY - Radius,
      CenterX + Radius, CenterY + Radius);
    for I := 0 to 7 do
    begin
      case I of
        0: begin Canvas.MoveTo(CenterX, CenterY - Radius - FluentScaleY(2)); Canvas.LineTo(CenterX, CenterY - Radius - FluentScaleY(5)); end;
        1: begin Canvas.MoveTo(CenterX + Radius, CenterY - Radius); Canvas.LineTo(CenterX + Radius + FluentScaleX(3), CenterY - Radius - FluentScaleY(3)); end;
        2: begin Canvas.MoveTo(CenterX + Radius + FluentScaleX(2), CenterY); Canvas.LineTo(CenterX + Radius + FluentScaleX(5), CenterY); end;
        3: begin Canvas.MoveTo(CenterX + Radius, CenterY + Radius); Canvas.LineTo(CenterX + Radius + FluentScaleX(3), CenterY + Radius + FluentScaleY(3)); end;
        4: begin Canvas.MoveTo(CenterX, CenterY + Radius + FluentScaleY(2)); Canvas.LineTo(CenterX, CenterY + Radius + FluentScaleY(5)); end;
        5: begin Canvas.MoveTo(CenterX - Radius, CenterY + Radius); Canvas.LineTo(CenterX - Radius - FluentScaleX(3), CenterY + Radius + FluentScaleY(3)); end;
        6: begin Canvas.MoveTo(CenterX - Radius - FluentScaleX(2), CenterY); Canvas.LineTo(CenterX - Radius - FluentScaleX(5), CenterY); end;
        7: begin Canvas.MoveTo(CenterX - Radius, CenterY - Radius); Canvas.LineTo(CenterX - Radius - FluentScaleX(3), CenterY - Radius - FluentScaleY(3)); end;
      end;
    end;
  end
  else
  begin
    Canvas.Ellipse(CenterX - Radius, CenterY - Radius,
      CenterX + Radius, CenterY + Radius);
    Canvas.Pen.Color := SurfaceColor;
    Canvas.Brush.Color := SurfaceColor;
    Canvas.Ellipse(CenterX - Radius + FluentScaleX(4),
      CenterY - Radius - FluentScaleY(2),
      CenterX + Radius + FluentScaleX(4),
      CenterY + Radius - FluentScaleY(2));
  end;

  finally
    Canvas.Pen.Color := OldPenColor;
    Canvas.Pen.Width := OldPenWidth;
    Canvas.Pen.Style := OldPenStyle;
    Canvas.Brush.Color := OldBrushColor;
    Canvas.Brush.Style := OldBrushStyle;
  end;
end;

end.
