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

type
  TFluentMetrics = record
    BorderWidth: Integer;
    PanelRadiusX: Integer;
    PanelRadiusY: Integer;
    TabHeight: Integer;
    TabRadiusX: Integer;
    TabRadiusY: Integer;
    TabHorizontalPadding: Integer;
    TabGap: Integer;
    TabTextRightPadding: Integer;
    TabAccentHeight: Integer;
    TabAddButtonWidth: Integer;
    TabAddButtonHeight: Integer;
    TabAddButtonGap: Integer;
    TabAddButtonInset: Integer;
    PathHeight: Integer;
    PathRadiusX: Integer;
    PathRadiusY: Integer;
    ColumnHeaderHeight: Integer;
    FileRowHeight: Integer;
    FileRowRadiusX: Integer;
    FileRowRadiusY: Integer;
    FileRowHorizontalMargin: Integer;
    FileRowFocusIndicatorWidth: Integer;
    PanelFooterHeight: Integer;
    CommandLineHeight: Integer;
    FunctionBarHeight: Integer;
    FunctionButtonHeight: Integer;
    FunctionButtonRadius: Integer;
    StatusBarHeight: Integer;
  end;

function FluentScaleX(AValue: Integer): Integer; inline;
function FluentScaleY(AValue: Integer): Integer; inline;
function FluentMetrics: TFluentMetrics;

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

function FluentMetrics: TFluentMetrics;
begin
  { Values are the 100% dimensions from the approved HTML reference. }
  Result.BorderWidth := FluentScaleX(1);
  Result.PanelRadiusX := FluentScaleX(10);
  Result.PanelRadiusY := FluentScaleY(10);
  Result.TabHeight := FluentScaleY(34);
  Result.TabRadiusX := FluentScaleX(8);
  Result.TabRadiusY := FluentScaleY(8);
  Result.TabHorizontalPadding := FluentScaleX(14);
  Result.TabGap := FluentScaleX(6);
  Result.TabTextRightPadding := FluentScaleX(14);
  Result.TabAccentHeight := FluentScaleY(2);
  Result.TabAddButtonWidth := FluentScaleX(28);
  Result.TabAddButtonHeight := FluentScaleY(30);
  Result.TabAddButtonGap := FluentScaleX(2);
  Result.TabAddButtonInset := FluentScaleY(4);
  Result.PathHeight := FluentScaleY(32);
  Result.PathRadiusX := FluentScaleX(8);
  Result.PathRadiusY := FluentScaleY(8);
  Result.ColumnHeaderHeight := FluentScaleY(28);
  Result.FileRowHeight := FluentScaleY(35);
  Result.FileRowRadiusX := FluentScaleX(6);
  Result.FileRowRadiusY := FluentScaleY(6);
  Result.FileRowHorizontalMargin := FluentScaleX(6);
  Result.FileRowFocusIndicatorWidth := FluentScaleX(3);
  Result.PanelFooterHeight := FluentScaleY(26);
  Result.CommandLineHeight := FluentScaleY(32);
  Result.FunctionBarHeight := FluentScaleY(42);
  Result.FunctionButtonHeight := FluentScaleY(30);
  Result.FunctionButtonRadius := FluentScaleY(6);
  Result.StatusBarHeight := FluentScaleY(28);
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
