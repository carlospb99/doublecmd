{
  Double Commander
  -------------------------------------------------------------------------
  Fluent visual foundation.

  This unit owns shared DPI-aware metrics and primitive surface drawing.
  Higher-level Fluent controls must use these primitives rather than
  implementing their own rounded geometry and border handling.
}

unit uFluentStyle;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Graphics, Controls, LCLIntf, Math;

function FluentScaleX(AValue: Integer): Integer; inline;
function FluentScaleY(AValue: Integer): Integer; inline;

procedure FluentDrawRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer;
  ABorderWidth: Integer = 1);

procedure FluentDrawTopRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer;
  ABorderWidth: Integer = 1);

implementation

function FluentScaleX(AValue: Integer): Integer; inline;
begin
  Result := ScaleX(AValue, 96);
end;

function FluentScaleY(AValue: Integer): Integer; inline;
begin
  Result := ScaleY(AValue, 96);
end;

procedure FluentDrawRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer;
  ABorderWidth: Integer);
var
  OldBrushStyle: TBrushStyle;
  OldBrushColor: TColor;
  OldPenStyle: TPenStyle;
  OldPenColor: TColor;
  OldPenWidth: Integer;
begin
  if (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then
    Exit;

  OldBrushStyle := ACanvas.Brush.Style;
  OldBrushColor := ACanvas.Brush.Color;
  OldPenStyle := ACanvas.Pen.Style;
  OldPenColor := ACanvas.Pen.Color;
  OldPenWidth := ACanvas.Pen.Width;
  try
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := AFillColor;
    if ABorderWidth > 0 then
    begin
      ACanvas.Pen.Style := psSolid;
      ACanvas.Pen.Color := ABorderColor;
      ACanvas.Pen.Width := ABorderWidth;
    end
    else
      ACanvas.Pen.Style := psClear;

    ACanvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom,
      Max(0, ARadiusX) * 2, Max(0, ARadiusY) * 2);
  finally
    ACanvas.Brush.Style := OldBrushStyle;
    ACanvas.Brush.Color := OldBrushColor;
    ACanvas.Pen.Style := OldPenStyle;
    ACanvas.Pen.Color := OldPenColor;
    ACanvas.Pen.Width := OldPenWidth;
  end;
end;

procedure FluentDrawTopRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer;
  ABorderWidth: Integer);
var
  OldBrushStyle: TBrushStyle;
  OldBrushColor: TColor;
  OldPenStyle: TPenStyle;
  OldPenColor: TColor;
  OldPenWidth: Integer;
  RadiusX, RadiusY: Integer;
begin
  if (ARect.Right <= ARect.Left) or (ARect.Bottom <= ARect.Top) then
    Exit;

  RadiusX := Min(Max(0, ARadiusX), (ARect.Right - ARect.Left) div 2);
  RadiusY := Min(Max(0, ARadiusY), (ARect.Bottom - ARect.Top) div 2);

  OldBrushStyle := ACanvas.Brush.Style;
  OldBrushColor := ACanvas.Brush.Color;
  OldPenStyle := ACanvas.Pen.Style;
  OldPenColor := ACanvas.Pen.Color;
  OldPenWidth := ACanvas.Pen.Width;
  try
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := AFillColor;
    if ABorderWidth > 0 then
    begin
      ACanvas.Pen.Style := psSolid;
      ACanvas.Pen.Color := ABorderColor;
      ACanvas.Pen.Width := ABorderWidth;
    end
    else
      ACanvas.Pen.Style := psClear;

    ACanvas.RoundRect(ARect.Left, ARect.Top, ARect.Right, ARect.Bottom,
      RadiusX * 2, RadiusY * 2);

    { Flatten only the lower corners; keep the upper corner geometry intact. }
    ACanvas.Pen.Style := psClear;
    ACanvas.FillRect(Rect(ARect.Left, ARect.Top + RadiusY,
      ARect.Right, ARect.Bottom));

    if ABorderWidth > 0 then
    begin
      ACanvas.Pen.Style := psSolid;
      ACanvas.Pen.Color := ABorderColor;
      ACanvas.Pen.Width := ABorderWidth;
      ACanvas.Line(ARect.Left, ARect.Top + RadiusY,
        ARect.Left, ARect.Bottom);
      ACanvas.Line(ARect.Right - 1, ARect.Top + RadiusY,
        ARect.Right - 1, ARect.Bottom);
      ACanvas.Line(ARect.Left, ARect.Bottom - 1,
        ARect.Right, ARect.Bottom - 1);
    end;
  finally
    ACanvas.Brush.Style := OldBrushStyle;
    ACanvas.Brush.Color := OldBrushColor;
    ACanvas.Pen.Style := OldPenStyle;
    ACanvas.Pen.Color := OldPenColor;
    ACanvas.Pen.Width := OldPenWidth;
  end;
end;

end.
