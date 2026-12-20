{
  Double Commander
  -------------------------------------------------------------------------
  Independent Fluent tab-strip presentation for TFileViewNotebook.
}

unit uFluentTabStrip;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, uFluentTheme, uFluentStyle, uFluentRenderer;

type
  TFluentTabActivateEvent = procedure(Sender: TObject; AIndex: Integer) of object;

  TFluentTabStrip = class(TCustomControl)
  private
    FTabCaptions: TStringList;
    FTabRects: array of TRect;
    FActiveIndex: Integer;
    FKeyboardIndex: Integer;
    FOnTabActivate: TFluentTabActivateEvent;
    FOnAddTab: TNotifyEvent;
    FAddButtonRect: TRect;
    FScrollLeftRect: TRect;
    FScrollRightRect: TRect;
    FFirstVisibleIndex: Integer;
    FHasMoreTabs: Boolean;
    FHotIndex: Integer;
    FHotAdd: Boolean;
    FHotScrollLeft: Boolean;
    FHotScrollRight: Boolean;
    FPressedIndex: Integer;
    FPressedAdd: Boolean;
    FPressedScrollLeft: Boolean;
    FPressedScrollRight: Boolean;
    procedure SetActiveIndex(AValue: Integer);
    procedure CaptionsChanged(Sender: TObject);
    function GetPalette: TFluentPalette;
  protected
    procedure Paint; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function IndexOfTabAt(const APoint: TPoint): Integer;
    function IsAddButtonAt(const APoint: TPoint): Boolean;
    function ScrollAt(const APoint: TPoint): Boolean;
    property TabCaptions: TStringList read FTabCaptions;
    property ActiveIndex: Integer read FActiveIndex write SetActiveIndex;
    property OnTabActivate: TFluentTabActivateEvent read FOnTabActivate write FOnTabActivate;
    property OnAddTab: TNotifyEvent read FOnAddTab write FOnAddTab;
  published
    property TabOrder;
    property TabStop;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnDragOver;
    property OnDragDrop;
  end;

implementation

uses
  Math, LCLIntf, LCLType;

constructor TFluentTabStrip.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Height := FluentMetrics.TabHeight;
  FActiveIndex := -1;
  FKeyboardIndex := -1;
  TabStop := True;
  FFirstVisibleIndex := 0;
  FHotIndex := -1;
  FPressedIndex := -1;
  FTabCaptions := TStringList.Create;
  FTabCaptions.OnChange := @CaptionsChanged;
  FluentApplyFont(Font, ffrPrimary);
end;

destructor TFluentTabStrip.Destroy;
begin
  FreeAndNil(FTabCaptions);
  inherited Destroy;
end;

function TFluentTabStrip.GetPalette: TFluentPalette;
begin
  Result := FluentCurrentPalette;
end;

procedure TFluentTabStrip.CaptionsChanged(Sender: TObject);
begin
  if FFirstVisibleIndex >= FTabCaptions.Count then
    FFirstVisibleIndex := Max(0, FTabCaptions.Count - 1);
  if FKeyboardIndex >= FTabCaptions.Count then
    FKeyboardIndex := FTabCaptions.Count;
  Invalidate;
end;

procedure TFluentTabStrip.SetActiveIndex(AValue: Integer);
begin
  if AValue < -1 then AValue := -1;
  if AValue >= FTabCaptions.Count then AValue := FTabCaptions.Count - 1;
  if FActiveIndex = AValue then Exit;
  FActiveIndex := AValue;
  FKeyboardIndex := AValue;
  if (AValue >= 0) and ((AValue >= Length(FTabRects)) or
     (FTabRects[AValue].Right <= FTabRects[AValue].Left)) then
    FFirstVisibleIndex := AValue;
  Invalidate;
end;

procedure TFluentTabStrip.Paint;
var
  Palette: TFluentPalette;
  Metrics: TFluentMetrics;
  I, X, TabsRight, RightEdge, TabWidth, TabTop, TextY, TextHeight, MaxTabWidth: Integer;
  TabRect, TextRect: TRect;
  AccentPoints: array[0..20] of TPoint;
  AccentRadiusX, AccentRadiusY: Integer;
  J: Integer;
  Angle: Double;
  OldAntialiasingMode: TAntialiasingMode;
  OldFont: TFont;
  OldBrushColor, OldPenColor: TColor;
  OldBrushStyle: TBrushStyle;
  OldPenStyle: TPenStyle;
  OldPenWidth: Integer;
  OverflowRight, HasOverflow: Boolean;
  FocusRect: TRect;
begin
  OldFont := TFont.Create;
  OldBrushColor := Canvas.Brush.Color;
  OldBrushStyle := Canvas.Brush.Style;
  OldPenColor := Canvas.Pen.Color;
  OldPenStyle := Canvas.Pen.Style;
  OldPenWidth := Canvas.Pen.Width;

  try
    OldFont.Assign(Canvas.Font);
    Palette := GetPalette;
  Metrics := FluentMetrics;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := Palette.Panel;
  Canvas.FillRect(ClientRect);
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := Metrics.BorderWidth;
  Canvas.Pen.Color := Palette.Border;
  Canvas.Line(0, ClientHeight - 1, ClientWidth, ClientHeight - 1);

  SetLength(FTabRects, FTabCaptions.Count);
  for I := 0 to High(FTabRects) do FTabRects[I] := Rect(0, 0, 0, 0);
  FAddButtonRect := Rect(0, 0, 0, 0);
  FScrollLeftRect := Rect(0, 0, 0, 0);
  FScrollRightRect := Rect(0, 0, 0, 0);

  Canvas.Font.Assign(Font);
  TextHeight := Canvas.TextHeight('Ag');
  MaxTabWidth := Metrics.TabMaxWidth;
  TabTop := Metrics.TabAddButtonInset;
  TextY := TabTop + (ClientHeight - TabTop - TextHeight) div 2;
  RightEdge := ClientWidth - Metrics.TabStripHorizontalInset;

  { First detect whether the current suffix needs overflow navigation. }
  X := Metrics.TabStripHorizontalInset;
  TabsRight := RightEdge - Metrics.TabAddButtonWidth -
    Metrics.TabAddButtonGap - Metrics.TabScrollButtonGap;
  OverflowRight := False;
  for I := FFirstVisibleIndex to FTabCaptions.Count - 1 do
  begin
    TabWidth := Min(Canvas.TextWidth(FTabCaptions[I]) +
      Metrics.TabHorizontalPadding * 2, MaxTabWidth);
    if X + TabWidth > TabsRight then
    begin
      OverflowRight := True;
      Break;
    end;
    Inc(X, TabWidth + Metrics.TabGap);
  end;

  HasOverflow := OverflowRight or (FFirstVisibleIndex > 0);
  if HasOverflow then
  begin
    { Reserve room for two compact navigation arrows after the add control. }
    TabsRight := RightEdge - Metrics.TabAddButtonWidth -
      Metrics.TabAddButtonGap * 2 - Metrics.TabScrollReservedWidth - Metrics.TabScrollAddGap;
    X := Metrics.TabStripHorizontalInset;
    OverflowRight := False;
    for I := FFirstVisibleIndex to FTabCaptions.Count - 1 do
    begin
      TabWidth := Min(Canvas.TextWidth(FTabCaptions[I]) +
        Metrics.TabHorizontalPadding * 2, MaxTabWidth);
      if X + TabWidth > TabsRight then
      begin
        OverflowRight := True;
        Break;
      end;
      Inc(X, TabWidth + Metrics.TabGap);
    end;
  end;

  FHasMoreTabs := OverflowRight;
  X := Metrics.TabStripHorizontalInset;
  for I := FFirstVisibleIndex to FTabCaptions.Count - 1 do
  begin
    TabWidth := Min(Canvas.TextWidth(FTabCaptions[I]) +
      Metrics.TabHorizontalPadding * 2, MaxTabWidth);
    if X + TabWidth > TabsRight then Break;
    TabRect := Rect(X, TabTop, X + TabWidth, ClientHeight);
    FTabRects[I] := TabRect;

    if I = FActiveIndex then
    begin
      FluentDrawTopRoundedSurface(Canvas, TabRect, Palette.Panel,
        Palette.Panel, Metrics.TabRadiusX, Metrics.TabRadiusY, 0);
      { Draw the accent as one continuous rounded path. Its two ends
        follow the same upper-corner radii as the tab surface. }
      AccentRadiusX := Min(Metrics.TabRadiusX,
        (TabRect.Right - TabRect.Left) div 2);
      AccentRadiusY := Min(Metrics.TabRadiusY,
        (TabRect.Bottom - TabRect.Top) div 2);
      for J := 0 to 10 do
      begin
        Angle := (180 + J * 9) * Pi / 180;
        AccentPoints[J] := Point(
          TabRect.Left + AccentRadiusX + Round(Cos(Angle) * AccentRadiusX),
          TabRect.Top + AccentRadiusY + 1 +
            Round(Sin(Angle) * AccentRadiusY));
      end;
      for J := 1 to 10 do
      begin
        Angle := (270 + J * 9) * Pi / 180;
        AccentPoints[10 + J] := Point(
          TabRect.Right - AccentRadiusX +
            Round(Cos(Angle) * AccentRadiusX),
          TabRect.Top + AccentRadiusY + 1 +
            Round(Sin(Angle) * AccentRadiusY));
      end;
      Canvas.Pen.Color := Palette.Accent;
      Canvas.Pen.Width := Metrics.TabAccentHeight;
      Canvas.Pen.Style := psSolid;
      OldAntialiasingMode := Canvas.AntialiasingMode;
      Canvas.AntialiasingMode := amOn;
      try
        Canvas.Polyline(AccentPoints);
      finally
        Canvas.AntialiasingMode := OldAntialiasingMode;
      end;
      Canvas.Font.Color := Palette.Text;
    end
    else
    begin
      if (I = FPressedIndex) then
        FluentDrawTopRoundedSurface(Canvas, TabRect, Palette.Selection,
          Palette.Selection, Metrics.TabRadiusX, Metrics.TabRadiusY, 0)
      else if I = FHotIndex then
        FluentDrawTopRoundedSurface(Canvas, TabRect, Palette.Hover,
          Palette.Hover, Metrics.TabRadiusX, Metrics.TabRadiusY, 0)
      else
        FluentDrawTopRoundedSurface(Canvas, TabRect, Palette.Header,
          Palette.Header, Metrics.TabRadiusX, Metrics.TabRadiusY, 0);
      Canvas.Font.Color := Palette.SecondaryText;
    end;

    TextRect := Rect(TabRect.Left + Metrics.TabHorizontalPadding, TabRect.Top,
      TabRect.Right - Metrics.TabTextRightPadding, TabRect.Bottom);
    Canvas.TextRect(TextRect, TextRect.Left, TextY, FTabCaptions[I]);
    if Focused and (FKeyboardIndex = I) then
    begin
      FocusRect := Rect(TabRect.Left + FluentScaleX(2),
        TabRect.Top + FluentScaleY(2), TabRect.Right - FluentScaleX(2),
        TabRect.Bottom - FluentScaleY(2));
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := Palette.Accent;
      Canvas.Pen.Width := Max(1, Metrics.BorderWidth);
      Canvas.Rectangle(FocusRect);
    end;
    Inc(X, TabWidth + Metrics.TabGap);
  end;

  { The add button follows the last visible tab, matching the reference layout. }
  FAddButtonRect := Rect(X + Metrics.TabAddButtonGap, Metrics.TabAddButtonInset,
    X + Metrics.TabAddButtonGap + Metrics.TabAddButtonWidth,
    Metrics.TabAddButtonInset + Metrics.TabAddButtonHeight);
  if FPressedAdd then
    FluentDrawRoundedSurface(Canvas, FAddButtonRect, Palette.Selection,
      Palette.Selection, Metrics.TabRadiusX, Metrics.TabRadiusY, 0)
  else if FHotAdd then
    FluentDrawRoundedSurface(Canvas, FAddButtonRect, Palette.Hover,
      Palette.Hover, Metrics.TabRadiusX, Metrics.TabRadiusY, 0);
  Canvas.Font.Color := Palette.SecondaryText;
  Canvas.Font.Size := Metrics.SecondaryFontSize;
  Canvas.TextOut(FAddButtonRect.Left +
    (Metrics.TabAddButtonWidth - Canvas.TextWidth('+')) div 2,
    FAddButtonRect.Top +
    (Metrics.TabAddButtonHeight - Canvas.TextHeight('+')) div 2, '+');
  if Focused and (FKeyboardIndex = FTabCaptions.Count) then
  begin
    FocusRect := Rect(FAddButtonRect.Left + FluentScaleX(1),
      FAddButtonRect.Top + FluentScaleY(1),
      FAddButtonRect.Right - FluentScaleX(1),
      FAddButtonRect.Bottom - FluentScaleY(1));
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := Palette.Accent;
    Canvas.Pen.Width := Max(1, Metrics.BorderWidth);
    Canvas.Rectangle(FocusRect);
  end;

  if HasOverflow then
  begin
    FScrollLeftRect := Rect(RightEdge - Metrics.TabScrollReservedWidth,
      Metrics.TabScrollVerticalInset,
      RightEdge - Metrics.TabScrollReservedWidth + Metrics.TabScrollButtonWidth,
      ClientHeight - Metrics.TabScrollVerticalInset);
    FScrollRightRect := Rect(RightEdge - Metrics.TabScrollRightInset - Metrics.TabScrollButtonWidth,
      Metrics.TabScrollVerticalInset,
      RightEdge - Metrics.TabScrollRightInset,
      ClientHeight - Metrics.TabScrollVerticalInset);
    if FPressedScrollLeft then
      FluentDrawRoundedSurface(Canvas, FScrollLeftRect, Palette.Selection,
        Palette.Selection, Metrics.TabRadiusX, Metrics.TabRadiusY, 0)
    else if FHotScrollLeft then
      FluentDrawRoundedSurface(Canvas, FScrollLeftRect, Palette.Hover,
        Palette.Hover, Metrics.TabRadiusX, Metrics.TabRadiusY, 0);
    if FPressedScrollRight then
      FluentDrawRoundedSurface(Canvas, FScrollRightRect, Palette.Selection,
        Palette.Selection, Metrics.TabRadiusX, Metrics.TabRadiusY, 0)
    else if FHotScrollRight then
      FluentDrawRoundedSurface(Canvas, FScrollRightRect, Palette.Hover,
        Palette.Hover, Metrics.TabRadiusX, Metrics.TabRadiusY, 0);
    Canvas.Font.Color := Palette.SecondaryText;
    if FFirstVisibleIndex > 0 then
      Canvas.TextOut(FScrollLeftRect.Left + Metrics.TabScrollGlyphInset,
        FScrollLeftRect.Top + Metrics.TabScrollGlyphVerticalInset, '<');
    if FHasMoreTabs then
      Canvas.TextOut(FScrollRightRect.Left + Metrics.TabScrollGlyphInset,
        FScrollRightRect.Top + Metrics.TabScrollGlyphVerticalInset, '>');
  end;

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

procedure TFluentTabStrip.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewHotIndex: Integer;
  NewHotAdd, NewHotScrollLeft, NewHotScrollRight: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  NewHotIndex := IndexOfTabAt(Point(X, Y));
  NewHotAdd := IsAddButtonAt(Point(X, Y));
  NewHotScrollLeft := PtInRect(FScrollLeftRect, Point(X, Y)) and
    (FFirstVisibleIndex > 0);
  NewHotScrollRight := PtInRect(FScrollRightRect, Point(X, Y)) and FHasMoreTabs;
  if (FHotIndex <> NewHotIndex) or (FHotAdd <> NewHotAdd) or
     (FHotScrollLeft <> NewHotScrollLeft) or
     (FHotScrollRight <> NewHotScrollRight) then
  begin
    FHotIndex := NewHotIndex;
    FHotAdd := NewHotAdd;
    FHotScrollLeft := NewHotScrollLeft;
    FHotScrollRight := NewHotScrollRight;
    if (FHotIndex >= 0) or FHotAdd or FHotScrollLeft or FHotScrollRight then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluentTabStrip.MouseLeave;
begin
  inherited MouseLeave;
  if (FHotIndex <> -1) or FHotAdd or FHotScrollLeft or FHotScrollRight then
  begin
    FHotIndex := -1;
    FHotAdd := False;
    FHotScrollLeft := False;
    FHotScrollRight := False;
    FPressedIndex := -1;
    FPressedAdd := False;
    FPressedScrollLeft := False;
    FPressedScrollRight := False;
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluentTabStrip.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if Button = mbLeft then
  begin
    FPressedIndex := IndexOfTabAt(Point(X, Y));
    FPressedAdd := IsAddButtonAt(Point(X, Y));
    FPressedScrollLeft := PtInRect(FScrollLeftRect, Point(X, Y)) and
      (FFirstVisibleIndex > 0);
    FPressedScrollRight := PtInRect(FScrollRightRect, Point(X, Y)) and FHasMoreTabs;
  end;
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then Invalidate;
end;

procedure TFluentTabStrip.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FPressedIndex := -1;
  FPressedAdd := False;
  FPressedScrollLeft := False;
  FPressedScrollRight := False;
  Invalidate;
end;

procedure TFluentTabStrip.DoEnter;
begin
  inherited DoEnter;
  FKeyboardIndex := FActiveIndex;
  if FKeyboardIndex < 0 then FKeyboardIndex := 0;
  Invalidate;
end;

procedure TFluentTabStrip.DoExit;
begin
  FKeyboardIndex := -1;
  Invalidate;
  inherited DoExit;
end;

procedure TFluentTabStrip.KeyDown(var Key: Word; Shift: TShiftState);
var
  LastIndex: Integer;
begin
  LastIndex := FTabCaptions.Count;
  case Key of
    VK_LEFT:
      begin
        if FKeyboardIndex < 0 then FKeyboardIndex := FActiveIndex;
        if FKeyboardIndex > 0 then Dec(FKeyboardIndex);
        FFirstVisibleIndex := FKeyboardIndex;
        Invalidate;
        Key := 0;
      end;
    VK_RIGHT:
      begin
        if FKeyboardIndex < 0 then FKeyboardIndex := FActiveIndex;
        if FKeyboardIndex < LastIndex then Inc(FKeyboardIndex);
        if FKeyboardIndex < LastIndex then FFirstVisibleIndex := FKeyboardIndex;
        Invalidate;
        Key := 0;
      end;
    VK_HOME:
      begin
        FKeyboardIndex := 0;
        FFirstVisibleIndex := 0;
        Invalidate;
        Key := 0;
      end;
    VK_END:
      begin
        FKeyboardIndex := LastIndex;
        FFirstVisibleIndex := Max(0, LastIndex - 1);
        Invalidate;
        Key := 0;
      end;
    VK_RETURN, VK_SPACE:
      begin
        if FKeyboardIndex = LastIndex then
        begin
          if Assigned(FOnAddTab) then FOnAddTab(Self);
        end
        else if (FKeyboardIndex >= 0) and
                (FKeyboardIndex < FTabCaptions.Count) then
        begin
          if Assigned(FOnTabActivate) then
            FOnTabActivate(Self, FKeyboardIndex);
        end;
        Key := 0;
      end;
  end;
  if Key <> 0 then inherited KeyDown(Key, Shift);
end;

function TFluentTabStrip.IndexOfTabAt(const APoint: TPoint): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FTabRects) do
    if (FTabRects[I].Right > FTabRects[I].Left) and
       PtInRect(FTabRects[I], APoint) then
      Exit(I);
end;

function TFluentTabStrip.IsAddButtonAt(const APoint: TPoint): Boolean;
begin
  Result := PtInRect(FAddButtonRect, APoint);
end;

function TFluentTabStrip.ScrollAt(const APoint: TPoint): Boolean;
begin
  Result := False;
  if PtInRect(FScrollLeftRect, APoint) and (FFirstVisibleIndex > 0) then
  begin
    Dec(FFirstVisibleIndex);
    if Focused then
      FKeyboardIndex := FFirstVisibleIndex;
    Invalidate;
    Exit(True);
  end;
  if PtInRect(FScrollRightRect, APoint) and FHasMoreTabs then
  begin
    Inc(FFirstVisibleIndex);
    if Focused then
      FKeyboardIndex := FFirstVisibleIndex;
    Invalidate;
    Exit(True);
  end;
end;

end.
