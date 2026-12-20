unit uFluentPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Controls, ExtCtrls, Graphics,
  uFluentTheme;

type
  { A presentation-only panel surface.
    It does not own file-view logic or change the behavior of child controls. }
  TFluentPanel = class(TPanel)
  private
    FPalette: TFluentPalette;
    FHasPalette: Boolean;
    FCornerRadius: Integer;
    FActive: Boolean;
    procedure SetActive(AValue: Boolean);
    procedure SetCornerRadius(AValue: Integer);
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure ApplyPalette(const AValue: TFluentPalette);
    property Active: Boolean read FActive write SetActive;
    property CornerRadius: Integer read FCornerRadius write SetCornerRadius;
  end;

implementation

uses
  Types;

constructor TFluentPanel.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BevelOuter := bvNone;
  BevelInner := bvNone;
  ParentBackground := False;
  FCornerRadius := 10;
  FActive := False;
  FHasPalette := False;
end;

procedure TFluentPanel.ApplyPalette(const AValue: TFluentPalette);
begin
  FPalette := AValue;
  FHasPalette := True;
  Color := FPalette.PanelBackground;
  Font.Color := FPalette.Text;
  Invalidate;
end;

procedure TFluentPanel.SetActive(AValue: Boolean);
begin
  if FActive = AValue then Exit;
  FActive := AValue;
  Invalidate;
end;

procedure TFluentPanel.SetCornerRadius(AValue: Integer);
begin
  if AValue < 0 then AValue := 0;
  if FCornerRadius = AValue then Exit;
  FCornerRadius := AValue;
  Invalidate;
end;

procedure TFluentPanel.Paint;
var
  R: TRect;
  SavedBrushStyle: TBrushStyle;
  SavedBrushColor: TColor;
  SavedPenStyle: TPenStyle;
  SavedPenColor: TColor;
  SavedPenWidth: Integer;
begin
  inherited Paint;
  if not FHasPalette then Exit;

  R := ClientRect;
  if (R.Right - R.Left <= 2) or (R.Bottom - R.Top <= 2) then Exit;
  InflateRect(R, -1, -1);

  SavedBrushStyle := Canvas.Brush.Style;
  SavedBrushColor := Canvas.Brush.Color;
  SavedPenStyle := Canvas.Pen.Style;
  SavedPenColor := Canvas.Pen.Color;
  SavedPenWidth := Canvas.Pen.Width;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := FPalette.PanelBackground;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := 1;
  if FActive then
    Canvas.Pen.Color := FPalette.Accent
  else
    Canvas.Pen.Color := FPalette.Border;

  if FCornerRadius > 0 then
    Canvas.RoundRect(R, FCornerRadius * 2, FCornerRadius * 2)
  else
    Canvas.Rectangle(R);

  Canvas.Brush.Style := SavedBrushStyle;
  Canvas.Brush.Color := SavedBrushColor;
  Canvas.Pen.Style := SavedPenStyle;
  Canvas.Pen.Color := SavedPenColor;
  Canvas.Pen.Width := SavedPenWidth;
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
