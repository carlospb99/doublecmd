unit uFluentLayout;

{$mode objfpc}{$H+}

interface

uses
  Types;

type
  TFluentLayoutMetrics = record
    OuterMarginX: Integer;
    OuterMarginY: Integer;
    SplitterThickness: Integer;
    PanelGap: Integer;
    ToolbarGap: Integer;
    MinPanelSize: Integer;
  end;

  TFluentPanelLayout = record
    LeftPanel: TRect;
    RightPanel: TRect;
    Splitter: TRect;
    MiddleToolbar: TRect;
  end;

function CalculateFluentPanelLayout(
  const AClientRect: TRect;
  AHorizontal: Boolean;
  ASplitterPercent: Double;
  AMiddleVisible: Boolean;
  AMiddleExtent: Integer;
  const AMetrics: TFluentLayoutMetrics
): TFluentPanelLayout;

implementation

function CalculateFluentPanelLayout(
  const AClientRect: TRect;
  AHorizontal: Boolean;
  ASplitterPercent: Double;
  AMiddleVisible: Boolean;
  AMiddleExtent: Integer;
  const AMetrics: TFluentLayoutMetrics
): TFluentPanelLayout;
var
  AxisOrigin, AxisLength: Integer;
  CrossOrigin, CrossLength: Integer;
  OuterMargin, GapTotal, Available, FirstExtent: Integer;
  SplitterStart, MiddleStart, RightStart: Integer;
begin
  Result.LeftPanel := Rect(0, 0, 0, 0);
  Result.RightPanel := Rect(0, 0, 0, 0);
  Result.Splitter := Rect(0, 0, 0, 0);
  Result.MiddleToolbar := Rect(0, 0, 0, 0);

  if AHorizontal then
  begin
    AxisOrigin := AClientRect.Top;
    AxisLength := AClientRect.Bottom - AClientRect.Top;
    CrossOrigin := AClientRect.Left + AMetrics.OuterMarginX;
    CrossLength := AClientRect.Right - AClientRect.Left - 2 * AMetrics.OuterMarginX;
    OuterMargin := AMetrics.OuterMarginY;
  end
  else
  begin
    AxisOrigin := AClientRect.Left;
    AxisLength := AClientRect.Right - AClientRect.Left;
    CrossOrigin := AClientRect.Top + AMetrics.OuterMarginY;
    CrossLength := AClientRect.Bottom - AClientRect.Top - 2 * AMetrics.OuterMarginY;
    OuterMargin := AMetrics.OuterMarginX;
  end;

  if CrossLength < 0 then CrossLength := 0;
  if AMiddleVisible then
    GapTotal := AMetrics.SplitterThickness + 3 * AMetrics.ToolbarGap + AMiddleExtent
  else
    GapTotal := AMetrics.PanelGap;

  Available := AxisLength - 2 * OuterMargin - GapTotal;
  if Available < 0 then Available := 0;

  if ASplitterPercent < 0 then ASplitterPercent := 0;
  if ASplitterPercent > 100 then ASplitterPercent := 100;
  FirstExtent := Round(Available * ASplitterPercent / 100.0);

  if Available >= 2 * AMetrics.MinPanelSize then
  begin
    if FirstExtent < AMetrics.MinPanelSize then
      FirstExtent := AMetrics.MinPanelSize;
    if FirstExtent > Available - AMetrics.MinPanelSize then
      FirstExtent := Available - AMetrics.MinPanelSize;
  end
  else
    FirstExtent := Available div 2;

  if AMiddleVisible then
  begin
    SplitterStart := AxisOrigin + OuterMargin + FirstExtent + AMetrics.ToolbarGap;
    MiddleStart := SplitterStart + AMetrics.SplitterThickness + AMetrics.ToolbarGap;
    RightStart := MiddleStart + AMiddleExtent + AMetrics.ToolbarGap;
  end
  else
  begin
    SplitterStart := AxisOrigin + OuterMargin + FirstExtent +
      (AMetrics.PanelGap - AMetrics.SplitterThickness) div 2;
    MiddleStart := 0;
    RightStart := AxisOrigin + OuterMargin + FirstExtent + AMetrics.PanelGap;
  end;

  if AHorizontal then
  begin
    Result.LeftPanel := Rect(
      CrossOrigin, AxisOrigin + OuterMargin,
      CrossOrigin + CrossLength, AxisOrigin + OuterMargin + FirstExtent
    );
    Result.Splitter := Rect(
      CrossOrigin, SplitterStart,
      CrossOrigin + CrossLength, SplitterStart + AMetrics.SplitterThickness
    );
    Result.RightPanel := Rect(
      CrossOrigin, RightStart,
      CrossOrigin + CrossLength, AxisOrigin + AxisLength - OuterMargin
    );
    if AMiddleVisible then
      Result.MiddleToolbar := Rect(
        CrossOrigin, MiddleStart,
        CrossOrigin + CrossLength, MiddleStart + AMiddleExtent
      );
  end
  else
  begin
    Result.LeftPanel := Rect(
      AxisOrigin + OuterMargin, CrossOrigin,
      AxisOrigin + OuterMargin + FirstExtent, CrossOrigin + CrossLength
    );
    Result.Splitter := Rect(
      SplitterStart, CrossOrigin,
      SplitterStart + AMetrics.SplitterThickness, CrossOrigin + CrossLength
    );
    Result.RightPanel := Rect(
      RightStart, CrossOrigin,
      AxisOrigin + AxisLength - OuterMargin, CrossOrigin + CrossLength
    );
    if AMiddleVisible then
      Result.MiddleToolbar := Rect(
        MiddleStart, CrossOrigin,
        MiddleStart + AMiddleExtent, CrossOrigin + CrossLength
      );
  end;
end;

end.
