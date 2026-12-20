{
  Double Commander
  -------------------------------------------------------------------------
  Stateless Fluent drawing primitives. Theme and metrics are resolved by
  uFluentTheme and uFluentStyle; controls own interaction and state.
}
unit uFluentRenderer;
{$mode objfpc}{$H+}
interface
uses Types, Graphics, Math;
procedure FluentDrawRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer; ABorderWidth: Integer = 1);
procedure FluentDrawTopRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer; ABorderWidth: Integer = 1);
procedure FluentDrawFocusIndicator(ACanvas: TCanvas; const ARect: TRect; AColor: TColor; AWidth: Integer);
procedure FluentDrawChevron(ACanvas: TCanvas; const ARect: TRect; AColor: TColor; AStrokeWidth: Integer = 1);
procedure FluentDrawCheckMark(ACanvas: TCanvas; const ARect: TRect; AColor: TColor; AStrokeWidth: Integer = 2);
implementation
procedure FluentDrawRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer; ABorderWidth: Integer);
var OBS: TBrushStyle; OBC: TColor; OPS: TPenStyle; OPC: TColor; OPW, RX, RY: Integer;
begin
  if (not Assigned(ACanvas)) or (ARect.Right<=ARect.Left) or (ARect.Bottom<=ARect.Top) then Exit;
  RX:=Min(Max(0,ARadiusX),(ARect.Right-ARect.Left) div 2);
  RY:=Min(Max(0,ARadiusY),(ARect.Bottom-ARect.Top) div 2);
  OBS:=ACanvas.Brush.Style; OBC:=ACanvas.Brush.Color; OPS:=ACanvas.Pen.Style;
  OPC:=ACanvas.Pen.Color; OPW:=ACanvas.Pen.Width;
  try
    ACanvas.Brush.Style:=bsSolid; ACanvas.Brush.Color:=AFillColor;
    if ABorderWidth>0 then begin ACanvas.Pen.Style:=psSolid; ACanvas.Pen.Color:=ABorderColor; ACanvas.Pen.Width:=ABorderWidth; end
    else ACanvas.Pen.Style:=psClear;
    ACanvas.RoundRect(ARect.Left,ARect.Top,ARect.Right,ARect.Bottom,RX*2,RY*2);
  finally
    ACanvas.Brush.Style:=OBS; ACanvas.Brush.Color:=OBC; ACanvas.Pen.Style:=OPS;
    ACanvas.Pen.Color:=OPC; ACanvas.Pen.Width:=OPW;
  end;
end;
procedure FluentDrawTopRoundedSurface(ACanvas: TCanvas; const ARect: TRect;
  AFillColor, ABorderColor: TColor; ARadiusX, ARadiusY: Integer; ABorderWidth: Integer);
var OBS: TBrushStyle; OBC: TColor; OPS: TPenStyle; OPC: TColor; OPW, RX, RY: Integer;
begin
  if (not Assigned(ACanvas)) or (ARect.Right<=ARect.Left) or (ARect.Bottom<=ARect.Top) then Exit;
  RX:=Min(Max(0,ARadiusX),(ARect.Right-ARect.Left) div 2);
  RY:=Min(Max(0,ARadiusY),(ARect.Bottom-ARect.Top) div 2);
  OBS:=ACanvas.Brush.Style; OBC:=ACanvas.Brush.Color; OPS:=ACanvas.Pen.Style;
  OPC:=ACanvas.Pen.Color; OPW:=ACanvas.Pen.Width;
  try
    ACanvas.Brush.Style:=bsSolid; ACanvas.Brush.Color:=AFillColor;
    if ABorderWidth>0 then begin ACanvas.Pen.Style:=psSolid; ACanvas.Pen.Color:=ABorderColor; ACanvas.Pen.Width:=ABorderWidth; end
    else ACanvas.Pen.Style:=psClear;
    ACanvas.RoundRect(ARect.Left,ARect.Top,ARect.Right,ARect.Bottom,RX*2,RY*2);
    ACanvas.Pen.Style:=psClear;
    ACanvas.FillRect(Rect(ARect.Left,ARect.Top+RY,ARect.Right,ARect.Bottom));
    if ABorderWidth>0 then begin
      ACanvas.Pen.Style:=psSolid; ACanvas.Pen.Color:=ABorderColor; ACanvas.Pen.Width:=ABorderWidth;
      ACanvas.Line(ARect.Left,ARect.Top+RY,ARect.Left,ARect.Bottom);
      ACanvas.Line(ARect.Right-1,ARect.Top+RY,ARect.Right-1,ARect.Bottom);
      ACanvas.Line(ARect.Left,ARect.Bottom-1,ARect.Right,ARect.Bottom-1);
    end;
  finally
    ACanvas.Brush.Style:=OBS; ACanvas.Brush.Color:=OBC; ACanvas.Pen.Style:=OPS;
    ACanvas.Pen.Color:=OPC; ACanvas.Pen.Width:=OPW;
  end;
end;
procedure FluentDrawFocusIndicator(ACanvas: TCanvas; const ARect: TRect; AColor: TColor; AWidth: Integer);
var OBS: TBrushStyle; OBC, OPC: TColor; OPS: TPenStyle; OPW: Integer;
begin
  if (not Assigned(ACanvas)) or (AWidth<=0) or (ARect.Right<=ARect.Left) or (ARect.Bottom<=ARect.Top) then Exit;
  OBS:=ACanvas.Brush.Style; OBC:=ACanvas.Brush.Color; OPS:=ACanvas.Pen.Style;
  OPC:=ACanvas.Pen.Color; OPW:=ACanvas.Pen.Width;
  try
    ACanvas.Brush.Style:=bsSolid; ACanvas.Brush.Color:=AColor; ACanvas.Pen.Style:=psClear;
    ACanvas.FillRect(Rect(ARect.Left,ARect.Top,Min(ARect.Right,ARect.Left+AWidth),ARect.Bottom));
  finally
    ACanvas.Brush.Style:=OBS; ACanvas.Brush.Color:=OBC; ACanvas.Pen.Style:=OPS;
    ACanvas.Pen.Color:=OPC; ACanvas.Pen.Width:=OPW;
  end;
end;
procedure FluentDrawChevron(ACanvas: TCanvas; const ARect: TRect; AColor: TColor; AStrokeWidth: Integer);
var OPS: TPenStyle; OPC: TColor; OPW, MX, MY: Integer;
begin
  if (not Assigned(ACanvas)) or (ARect.Right<=ARect.Left) or (ARect.Bottom<=ARect.Top) then Exit;
  OPS:=ACanvas.Pen.Style; OPC:=ACanvas.Pen.Color; OPW:=ACanvas.Pen.Width;
  try
    ACanvas.Pen.Style:=psSolid; ACanvas.Pen.Color:=AColor; ACanvas.Pen.Width:=Max(1,AStrokeWidth);
    MX:=(ARect.Left+ARect.Right) div 2; MY:=(ARect.Top+ARect.Bottom) div 2;
    ACanvas.Line(ARect.Left,ARect.Top,MX,MY); ACanvas.Line(MX,MY,ARect.Left,ARect.Bottom);
  finally ACanvas.Pen.Style:=OPS; ACanvas.Pen.Color:=OPC; ACanvas.Pen.Width:=OPW; end;
end;
procedure FluentDrawCheckMark(ACanvas: TCanvas; const ARect: TRect; AColor: TColor; AStrokeWidth: Integer);
var OPS: TPenStyle; OPC: TColor; OPW, W, H: Integer;
begin
  if (not Assigned(ACanvas)) or (ARect.Right<=ARect.Left) or (ARect.Bottom<=ARect.Top) then Exit;
  W:=ARect.Right-ARect.Left; H:=ARect.Bottom-ARect.Top;
  OPS:=ACanvas.Pen.Style; OPC:=ACanvas.Pen.Color; OPW:=ACanvas.Pen.Width;
  try
    ACanvas.Pen.Style:=psSolid; ACanvas.Pen.Color:=AColor; ACanvas.Pen.Width:=Max(1,AStrokeWidth);
    ACanvas.Line(ARect.Left+W*2 div 10,ARect.Top+H*5 div 10,ARect.Left+W*4 div 10,ARect.Top+H*7 div 10);
    ACanvas.Line(ARect.Left+W*4 div 10,ARect.Top+H*7 div 10,ARect.Left+W*8 div 10,ARect.Top+H*3 div 10);
  finally ACanvas.Pen.Style:=OPS; ACanvas.Pen.Color:=OPC; ACanvas.Pen.Width:=OPW; end;
end;
end.
