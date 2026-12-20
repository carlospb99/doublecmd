unit uFluentFilePanel;

{$mode objfpc}{$H+}

interface

uses
  Graphics, Types;

type
  { Drawing primitives for the Fluent file-panel presentation.
    This unit deliberately has no dependency on file sources or file-view
    classes: it only paints the visual state supplied by the caller. }
  TFluentFilePanelPainter = class
  public
    class procedure DrawCellSurface(ACanvas: TCanvas; const ARect: TRect;
      AColor, AAccentColor: TColor; AColumn, AColumnCount: Integer;
      ACornerX, ACornerY, AMarginX, AMarginY, AAccentWidth: Integer;
      AFocused: Boolean); static;
    class procedure DrawSelectionCheck(ACanvas: TCanvas; const ARect: TRect;
      AAccentColor, ACheckColor: TColor; ACornerX, ACornerY,
      AStrokeWidth: Integer); static;
    class procedure DrawHeaderSurface(ACanvas: TCanvas; const ARect: TRect;
      AHeaderColor, ABorderColor: TColor; ABorderWidth: Integer); static;
  end;

implementation

class procedure TFluentFilePanelPainter.DrawCellSurface(ACanvas: TCanvas;
  const ARect: TRect; AColor, AAccentColor: TColor;
  AColumn, AColumnCount: Integer; ACornerX, ACornerY,
  AMarginX, AMarginY, AAccentWidth: Integer; AFocused: Boolean);
var
  SurfaceRect: TRect;
  AccentRect: TRect;
begin
  if (ACornerX <= 0) or (ACornerY <= 0) or
     (ARect.Height <= 2 * AMarginY) or (AColumnCount <= 0) then
  begin
    ACanvas.Brush.Color := AColor;
    ACanvas.FillRect(ARect);
    Exit;
  end;

  SurfaceRect := ARect;
  Inc(SurfaceRect.Top, AMarginY);
  Dec(SurfaceRect.Bottom, AMarginY);

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := AColor;
  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := AColor;

  if AColumnCount = 1 then
  begin
    Inc(SurfaceRect.Left, AMarginX);
    Dec(SurfaceRect.Right, AMarginX);
    ACanvas.RoundRect(SurfaceRect, ACornerX * 2, ACornerY * 2);
  end
  else if AColumn = 0 then
  begin
    Inc(SurfaceRect.Left, AMarginX);
    ACanvas.RoundRect(SurfaceRect, ACornerX * 2, ACornerY * 2);
    ACanvas.FillRect(Rect(ARect.Right - ACornerX, SurfaceRect.Top,
      ARect.Right, SurfaceRect.Bottom));
  end
  else if AColumn = AColumnCount - 1 then
  begin
    Dec(SurfaceRect.Right, AMarginX);
    ACanvas.RoundRect(SurfaceRect, ACornerX * 2, ACornerY * 2);
    ACanvas.FillRect(Rect(ARect.Left, SurfaceRect.Top,
      ARect.Left + ACornerX, SurfaceRect.Bottom));
  end
  else
    ACanvas.FillRect(SurfaceRect);

  if AFocused and (AColumn = 0) and (AAccentWidth > 0) then
  begin
    AccentRect := Rect(
      ARect.Left + AMarginX,
      SurfaceRect.Top + ACornerY,
      ARect.Left + AMarginX + AAccentWidth,
      SurfaceRect.Bottom - ACornerY);
    ACanvas.Brush.Color := AAccentColor;
    ACanvas.FillRect(AccentRect);
  end;
end;

class procedure TFluentFilePanelPainter.DrawHeaderSurface(ACanvas: TCanvas;
  const ARect: TRect; AHeaderColor, ABorderColor: TColor;
  ABorderWidth: Integer);
var
  SavedBrushStyle: TBrushStyle;
  SavedBrushColor: TColor;
  SavedPenStyle: TPenStyle;
  SavedPenColor: TColor;
  SavedPenWidth: Integer;
begin
  SavedBrushStyle := ACanvas.Brush.Style;
  SavedBrushColor := ACanvas.Brush.Color;
  SavedPenStyle := ACanvas.Pen.Style;
  SavedPenColor := ACanvas.Pen.Color;
  SavedPenWidth := ACanvas.Pen.Width;

  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := AHeaderColor;
  ACanvas.Pen.Style := psClear;
  ACanvas.FillRect(ARect);

  if ABorderWidth > 0 then
  begin
    ACanvas.Pen.Style := psSolid;
    ACanvas.Pen.Width := ABorderWidth;
    ACanvas.Pen.Color := ABorderColor;
    ACanvas.Line(ARect.Left, ARect.Bottom - 1,
      ARect.Right, ARect.Bottom - 1);
  end;

  ACanvas.Brush.Style := SavedBrushStyle;
  ACanvas.Brush.Color := SavedBrushColor;
  ACanvas.Pen.Style := SavedPenStyle;
  ACanvas.Pen.Color := SavedPenColor;
  ACanvas.Pen.Width := SavedPenWidth;
end;

class procedure TFluentFilePanelPainter.DrawSelectionCheck(ACanvas: TCanvas;
  const ARect: TRect; AAccentColor, ACheckColor: TColor;
  ACornerX, ACornerY, AStrokeWidth: Integer);
begin
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := AAccentColor;
  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := AAccentColor;
  ACanvas.RoundRect(ARect, ACornerX, ACornerY);

  ACanvas.Pen.Width := AStrokeWidth;
  ACanvas.Pen.Color := ACheckColor;
  ACanvas.Line(
    ARect.Left + (ARect.Width div 4),
    ARect.Top + (ARect.Height div 2),
    ARect.Left + (ARect.Width * 3 div 8),
    ARect.Top + (ARect.Height * 5 div 8));
  ACanvas.Line(
    ARect.Left + (ARect.Width * 3 div 8),
    ARect.Top + (ARect.Height * 5 div 8),
    ARect.Left + (ARect.Width * 3 div 4),
    ARect.Top + (ARect.Height div 3));
  ACanvas.Brush.Style := bsClear;
end;

end.
