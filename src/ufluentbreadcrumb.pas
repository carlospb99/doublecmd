{
  Double Commander
  -------------------------------------------------------------------------
  Fluent breadcrumb control. Presentation and hit-testing are independent
  from the file source; navigation is delegated through OnSegmentClick.
}

unit uFluentBreadcrumb;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Controls, uFluentTheme, uFluentStyle, uFluentRenderer;

type
  TFluentBreadcrumbSegmentClick = procedure(Sender: TObject;
    const APath: String) of object;

  TFluentBreadcrumb = class(TCustomControl)
  private
    FPath: String;
    FSegmentTexts: TStringList;
    FSegmentPaths: TStringList;
    FSegmentRects: array of TRect;
    FHotIndex: Integer;
    FKeyboardIndex: Integer;
    FFirstVisibleIndex: Integer;
    FPressedIndex: Integer;
    FRefreshRect: TRect;
    FHotRefresh: Boolean;
    FPressedRefresh: Boolean;
    FActive: Boolean;
    FOnSegmentClick: TFluentBreadcrumbSegmentClick;
    FOnRefreshClick: TNotifyEvent;
    FOnBlankClick: TNotifyEvent;
    procedure SetPath(const AValue: String);
    procedure SetActive(AValue: Boolean);
    procedure RebuildSegments;
    function IndexOfSegmentAt(const APoint: TPoint): Integer;
  protected
    procedure Paint; override;
    procedure DoEnter; override;
    procedure DoExit; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Path: String read FPath write SetPath;
    property Active: Boolean read FActive write SetActive;
  published
    property OnSegmentClick: TFluentBreadcrumbSegmentClick
      read FOnSegmentClick write FOnSegmentClick;
    property OnRefreshClick: TNotifyEvent
      read FOnRefreshClick write FOnRefreshClick;
    property OnBlankClick: TNotifyEvent
      read FOnBlankClick write FOnBlankClick;
    property OnClick;
    property OnDblClick;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelUp;
    property OnMouseWheelDown;
    property OnShowHint;
    property ShowHint;
    property Visible;
    property Enabled;
    property Align;
    property Anchors;
    property Constraints;
    property Font;
    property ParentFont;
    property PopupMenu;
    property TabOrder;
    property TabStop;
  end;

implementation

uses
  Math, LCLType;

constructor TFluentBreadcrumb.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];
  DoubleBuffered := True;
  Height := FluentMetrics.PathHeight;
  FSegmentTexts := TStringList.Create;
  FSegmentPaths := TStringList.Create;
  FHotIndex := -1;
  FKeyboardIndex := -1;
  FFirstVisibleIndex := 0;
  FPressedIndex := -1;
  FHotRefresh := False;
  FPressedRefresh := False;
  FActive := True;
  TabStop := True;
  FluentApplyFont(Font, ffrPrimary);
end;

destructor TFluentBreadcrumb.Destroy;
begin
  FreeAndNil(FSegmentPaths);
  FreeAndNil(FSegmentTexts);
  inherited Destroy;
end;

procedure TFluentBreadcrumb.SetPath(const AValue: String);
begin
  if FPath = AValue then Exit;
  FPath := AValue;
  RebuildSegments;
  Invalidate;
end;

procedure TFluentBreadcrumb.SetActive(AValue: Boolean);
begin
  if FActive = AValue then Exit;
  FActive := AValue;
  Invalidate;
end;

procedure TFluentBreadcrumb.RebuildSegments;
var
  Parts: TStringList;
  NormalizedPath: String;
  RootPath: String;
  RemainingPath: String;
  CurrentPath: String;
  Part: String;
  P: Integer;
  I: Integer;
begin
  FSegmentTexts.BeginUpdate;
  FSegmentPaths.BeginUpdate;
  try
    FSegmentTexts.Clear;
    FSegmentPaths.Clear;
    NormalizedPath := StringReplace(FPath, '/', PathDelim, [rfReplaceAll]);
    NormalizedPath := ExcludeTrailingPathDelimiter(NormalizedPath);
    if (NormalizedPath = '') and (FPath <> '') then
      NormalizedPath := FPath;
    RootPath := ExtractFileDrive(NormalizedPath);
    if RootPath <> '' then
    begin
      RemainingPath := Copy(NormalizedPath, Length(RootPath) + 1, MaxInt);
      RootPath := IncludeTrailingPathDelimiter(RootPath);
    end
    else if (NormalizedPath <> '') and (NormalizedPath[1] = PathDelim) then
    begin
      RootPath := PathDelim;
      RemainingPath := Copy(NormalizedPath, 2, MaxInt);
    end
    else
    begin
      RootPath := '';
      RemainingPath := NormalizedPath;
    end;

    CurrentPath := RootPath;
    if RootPath <> '' then
    begin
      FSegmentTexts.Add(RootPath);
      FSegmentPaths.Add(RootPath);
    end;

    Parts := TStringList.Create;
    try
      ExtractStrings([PathDelim], [], PChar(RemainingPath), Parts);
      for I := 0 to Parts.Count - 1 do
      begin
        Part := Parts[I];
        if Part = '' then Continue;
        if CurrentPath = '' then
          CurrentPath := Part
        else
          CurrentPath := IncludeTrailingPathDelimiter(CurrentPath) + Part;
        FSegmentTexts.Add(Part);
        FSegmentPaths.Add(CurrentPath);
      end;
    finally
      Parts.Free;
    end;

    if (FSegmentTexts.Count = 0) and (FPath <> '') then
    begin
      FSegmentTexts.Add(FPath);
      FSegmentPaths.Add(FPath);
    end;
  finally
    FSegmentPaths.EndUpdate;
    FSegmentTexts.EndUpdate;
  end;
  SetLength(FSegmentRects, FSegmentTexts.Count);
  for P := 0 to High(FSegmentRects) do
    FSegmentRects[P] := Rect(0, 0, 0, 0);
  FHotIndex := -1;
  FPressedIndex := -1;
  if FKeyboardIndex > FSegmentTexts.Count then
    FKeyboardIndex := FSegmentTexts.Count;
  Invalidate;
end;

procedure TFluentBreadcrumb.Paint;
var
  Palette: TFluentPalette;
  Metrics: TFluentMetrics;
  I, FirstVisible, X, Y, TextHeight, TextWidth, AvailableWidth: Integer;
  SegmentWidth, ChevronWidth, TotalWidth: Integer;
  TextRect, ChevronRect: TRect;
  OldFont: TFont;
  OldPenColor: TColor;
  OldPenWidth: Integer;
  OldPenStyle: TPenStyle;
  OldFontStyle: TFontStyles;
  OldBrushStyle: TBrushStyle;
  OldBrushColor: TColor;
  EllipsisWidth: Integer;
  FocusRect: TRect;
begin
  Palette := FluentCurrentPalette;
  Metrics := FluentMetrics;
  OldBrushStyle := Canvas.Brush.Style;
  OldBrushColor := Canvas.Brush.Color;
  OldPenColor := Canvas.Pen.Color;
  OldPenWidth := Canvas.Pen.Width;
  OldPenStyle := Canvas.Pen.Style;
  OldFont := TFont.Create;
  try
    OldFont.Assign(Canvas.Font);
    Canvas.Brush.Style := bsSolid;
  // The breadcrumb sits inside a file panel, so its rounded corners
  // must reveal the panel surface rather than the window background.
  Canvas.Brush.Color := Palette.Panel;
  Canvas.FillRect(ClientRect);
  FluentDrawRoundedSurface(Canvas, ClientRect, Palette.Button,
    Palette.Border, Metrics.PathRadiusX, Metrics.PathRadiusY,
    Metrics.BorderWidth);

  SetLength(FSegmentRects, FSegmentTexts.Count);
  for I := 0 to High(FSegmentRects) do
    FSegmentRects[I] := Rect(0, 0, 0, 0);

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Assign(Font);
  Canvas.Font.Color := Palette.Text;
  TextHeight := Canvas.TextHeight('Ag');
  Y := (ClientHeight - TextHeight) div 2;
  X := Metrics.PathPaddingLeft;
  FRefreshRect := Rect(Max(0, ClientWidth - FluentScaleX(34)), 0,
    Max(0, ClientWidth - FluentScaleX(4)), ClientHeight);
  AvailableWidth := Max(0, FRefreshRect.Left - X - FluentScaleX(4));
  ChevronWidth := Metrics.PathChevronSize + Metrics.PathSegmentGap * 2;

  FirstVisible := 0;
  TotalWidth := 0;
  for I := 0 to FSegmentTexts.Count - 1 do
  begin
    Inc(TotalWidth, Canvas.TextWidth(FSegmentTexts[I]));
    if I < FSegmentTexts.Count - 1 then
      Inc(TotalWidth, ChevronWidth);
  end;
  while (FirstVisible < FSegmentTexts.Count - 1) and
        (TotalWidth > AvailableWidth) do
  begin
    Dec(TotalWidth, Canvas.TextWidth(FSegmentTexts[FirstVisible]) + ChevronWidth);
    Inc(FirstVisible);
  end;
  FFirstVisibleIndex := FirstVisible;
  if Focused and (FKeyboardIndex < FirstVisible) then
    FKeyboardIndex := FirstVisible;

  if FirstVisible > 0 then
  begin
    Canvas.Font.Color := Palette.SecondaryText;
    EllipsisWidth := Canvas.TextWidth('…');
    TextRect := Rect(X, Y, Min(FRefreshRect.Left - FluentScaleX(4), X + EllipsisWidth), Y + TextHeight);
    Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, '…');
    Inc(X, EllipsisWidth + Metrics.PathSegmentGap);
    Canvas.Font.Color := Palette.Text;
  end;

  OldFontStyle := Canvas.Font.Style;
  for I := FirstVisible to FSegmentTexts.Count - 1 do
  begin
    TextWidth := Canvas.TextWidth(FSegmentTexts[I]);
    SegmentWidth := Min(TextWidth, Max(0, FRefreshRect.Left - X - FluentScaleX(4)));
    TextRect := Rect(X, Y, X + SegmentWidth, Y + TextHeight);
    FSegmentRects[I] := TextRect;

    if I = FSegmentTexts.Count - 1 then
      Canvas.Font.Style := OldFontStyle + [fsBold]
    else
      Canvas.Font.Style := OldFontStyle;

    if I = FHotIndex then
    begin
      FluentDrawRoundedSurface(Canvas,
        Rect(TextRect.Left - FluentScaleX(3), TextRect.Top - FluentScaleY(3),
             TextRect.Right + FluentScaleX(3), TextRect.Bottom + FluentScaleY(3)),
        Palette.Hover, Palette.Hover, FluentScaleX(4), FluentScaleY(4), 0);
      if FActive then Canvas.Font.Color := Palette.Accent
      else Canvas.Font.Color := Palette.SecondaryText;
    end
    else if not FActive then
      Canvas.Font.Color := Palette.SecondaryText
    else
      Canvas.Font.Color := Palette.Text;

    Canvas.TextRect(TextRect, TextRect.Left, TextRect.Top, FSegmentTexts[I]);
    if Focused and (FKeyboardIndex = I) then
    begin
      FocusRect := Rect(TextRect.Left - FluentScaleX(4), TextRect.Top - FluentScaleY(3),
        TextRect.Right + FluentScaleX(4), TextRect.Bottom + FluentScaleY(3));
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := Palette.Accent;
      Canvas.Pen.Width := Max(1, Metrics.BorderWidth);
      Canvas.Rectangle(FocusRect);
    end;
    Inc(X, SegmentWidth);
    if I < FSegmentTexts.Count - 1 then
    begin
      Inc(X, Metrics.PathSegmentGap);
      ChevronRect := Rect(X, Y + (TextHeight - Metrics.PathChevronSize) div 2,
        X + Metrics.PathChevronSize, Y + (TextHeight + Metrics.PathChevronSize) div 2);
      FluentDrawChevron(Canvas, ChevronRect, Palette.SecondaryText,
        Max(1, FluentScaleX(1)));
      Inc(X, Metrics.PathChevronSize + Metrics.PathSegmentGap);
    end;
  end;
  Canvas.Font.Style := OldFontStyle;
  if FPressedRefresh then
    FluentDrawRoundedSurface(Canvas,
      Rect(FRefreshRect.Left + FluentScaleX(2), FRefreshRect.Top + FluentScaleY(2),
           FRefreshRect.Right - FluentScaleX(2), FRefreshRect.Bottom - FluentScaleY(2)),
      Palette.Selection, Palette.Selection, FluentScaleX(5), FluentScaleY(5), 0)
  else if FHotRefresh then
    FluentDrawRoundedSurface(Canvas,
      Rect(FRefreshRect.Left + FluentScaleX(2), FRefreshRect.Top + FluentScaleY(2),
           FRefreshRect.Right - FluentScaleX(2), FRefreshRect.Bottom - FluentScaleY(2)),
      Palette.Hover, Palette.Hover, FluentScaleX(5), FluentScaleY(5), 0);
  if Focused and (FKeyboardIndex = FSegmentTexts.Count) then
  begin
    FocusRect := Rect(FRefreshRect.Left + FluentScaleX(2), FRefreshRect.Top + FluentScaleY(2),
      FRefreshRect.Right - FluentScaleX(2), FRefreshRect.Bottom - FluentScaleY(2));
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := Palette.Accent;
    Canvas.Pen.Width := Max(1, Metrics.BorderWidth);
    Canvas.Rectangle(FocusRect);
  end;
  if Enabled and FActive then
    Canvas.Font.Color := Palette.Accent
  else
    Canvas.Font.Color := Palette.SecondaryText;
  Canvas.Font.Size := Metrics.SecondaryFontSize;
  Canvas.TextOut(FRefreshRect.Left +
    (FRefreshRect.Width - Canvas.TextWidth('↻')) div 2,
    FRefreshRect.Top + (FRefreshRect.Height - Canvas.TextHeight('↻')) div 2, '↻');
  Canvas.Font.Assign(Font);
  finally
    Canvas.Font.Assign(OldFont);
    OldFont.Free;
    Canvas.Pen.Color := OldPenColor;
    Canvas.Pen.Width := OldPenWidth;
    Canvas.Pen.Style := OldPenStyle;
    Canvas.Brush.Color := OldBrushColor;
    Canvas.Brush.Style := OldBrushStyle;
  end;
end;

procedure TFluentBreadcrumb.DoEnter;
begin
  inherited DoEnter;
  FKeyboardIndex := FFirstVisibleIndex;
  Invalidate;
end;

procedure TFluentBreadcrumb.DoExit;
begin
  FKeyboardIndex := -1;
  Invalidate;
  inherited DoExit;
end;

procedure TFluentBreadcrumb.KeyDown(var Key: Word; Shift: TShiftState);
var
  I: Integer;
  LastIndex: Integer;
begin
  LastIndex := FSegmentTexts.Count;
  case Key of
    VK_LEFT:
      begin
        if FKeyboardIndex = LastIndex then
          I := LastIndex - 1
        else
          I := FKeyboardIndex - 1;
        while (I >= FFirstVisibleIndex) and
              ((I >= Length(FSegmentRects)) or
               (FSegmentRects[I].Right <= FSegmentRects[I].Left)) do
          Dec(I);
        if I >= FFirstVisibleIndex then
          FKeyboardIndex := I
        else if FKeyboardIndex = LastIndex then
          FKeyboardIndex := LastIndex;
        Invalidate;
        Key := 0;
      end;
    VK_RIGHT:
      begin
        I := Max(FKeyboardIndex + 1, FFirstVisibleIndex);
        while (I < LastIndex) and
              ((I >= Length(FSegmentRects)) or
               (FSegmentRects[I].Right <= FSegmentRects[I].Left)) do
          Inc(I);
        if I < LastIndex then
          FKeyboardIndex := I
        else
          FKeyboardIndex := LastIndex;
        Invalidate;
        Key := 0;
      end;
    VK_HOME:
      begin
        FKeyboardIndex := FFirstVisibleIndex;
        Invalidate;
        Key := 0;
      end;
    VK_END:
      begin
        FKeyboardIndex := LastIndex;
        Invalidate;
        Key := 0;
      end;
    VK_RETURN, VK_SPACE:
      begin
        if FKeyboardIndex = LastIndex then
        begin
          if Assigned(FOnRefreshClick) then FOnRefreshClick(Self);
        end
        else if (FKeyboardIndex >= FFirstVisibleIndex) and
                (FKeyboardIndex >= 0) and
                (FKeyboardIndex < FSegmentPaths.Count) then
        begin
          if Assigned(FOnSegmentClick) then
            FOnSegmentClick(Self, FSegmentPaths[FKeyboardIndex]);
        end;
        Key := 0;
      end;
  end;
  if Key <> 0 then inherited KeyDown(Key, Shift);
end;

function TFluentBreadcrumb.IndexOfSegmentAt(const APoint: TPoint): Integer;
var
  I: Integer;
begin
  Result := -1;
  for I := 0 to High(FSegmentRects) do
    if (FSegmentRects[I].Right > FSegmentRects[I].Left) and
       PtInRect(FSegmentRects[I], APoint) then
      Exit(I);
end;

procedure TFluentBreadcrumb.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewHotIndex: Integer;
  NewHotRefresh: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  NewHotIndex := IndexOfSegmentAt(Point(X, Y));
  NewHotRefresh := PtInRect(FRefreshRect, Point(X, Y));
  if (FHotIndex <> NewHotIndex) or (FHotRefresh <> NewHotRefresh) then
  begin
    FHotIndex := NewHotIndex;
    FHotRefresh := NewHotRefresh;
    if (FHotIndex >= 0) or FHotRefresh then
      Cursor := crHandPoint
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluentBreadcrumb.MouseLeave;
begin
  inherited MouseLeave;
  if (FHotIndex <> -1) or FHotRefresh then
  begin
    FHotIndex := -1;
    FHotRefresh := False;
    Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TFluentBreadcrumb.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FPressedRefresh := (Button = mbLeft) and PtInRect(FRefreshRect, Point(X, Y));
  FPressedIndex := IndexOfSegmentAt(Point(X, Y));
  inherited MouseDown(Button, Shift, X, Y);
  if FPressedRefresh then Invalidate;
end;

procedure TFluentBreadcrumb.MouseUp(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  ReleasedIndex: Integer;
begin
  ReleasedIndex := IndexOfSegmentAt(Point(X, Y));
  inherited MouseUp(Button, Shift, X, Y);
  if (Button = mbLeft) and FPressedRefresh then
  begin
    if PtInRect(FRefreshRect, Point(X, Y)) and Assigned(FOnRefreshClick) then
      FOnRefreshClick(Self);
  end
  else if (Button = mbLeft) and (ReleasedIndex >= 0) and
     (ReleasedIndex = FPressedIndex) then
  begin
    if Assigned(FOnSegmentClick) then
      FOnSegmentClick(Self, FSegmentPaths[ReleasedIndex]);
  end
  else if (Button = mbLeft) and (FPressedIndex < 0) and
          (ReleasedIndex < 0) and
          (not PtInRect(FRefreshRect, Point(X, Y))) then
  begin
    if Assigned(FOnBlankClick) then FOnBlankClick(Self);
  end;
  FPressedIndex := -1;
  FPressedRefresh := False;
  Invalidate;
end;

end.
