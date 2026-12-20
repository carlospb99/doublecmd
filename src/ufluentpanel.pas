unit uFluentPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, Controls, LCLIntf, uGlobs, uFluentTheme, uFluentStyle, uFluentRenderer;

type
  TFluentPanel = class(TCustomControl)
  private
    FFluentActive: Boolean;
    procedure SetFluentActive(AValue: Boolean);
  protected
    procedure AdjustClientRect(var ARect: TRect); override;
    procedure Paint; override;
  public
    constructor Create(TheOwner: TComponent); override;
    property FluentActive: Boolean read FFluentActive write SetFluentActive;
  published
    property Align;
    property Anchors;
    property ClientHeight;
    property ClientWidth;
    property Color;
    property Constraints;
    property Enabled;
    property ParentColor;
    property ParentFont;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnMouseDown;
    property OnResize;
  end;

implementation

constructor TFluentPanel.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  ControlStyle := ControlStyle + [csAcceptsControls, csOpaque];
  DoubleBuffered := True;
  Color := clBtnFace;
end;

procedure TFluentPanel.SetFluentActive(AValue: Boolean);
begin
  if FFluentActive = AValue then Exit;
  FFluentActive := AValue;
  Invalidate;
end;

procedure TFluentPanel.AdjustClientRect(var ARect: TRect);
var
  Metrics: TFluentMetrics;
  InsetX, InsetY: Integer;
begin
  inherited AdjustClientRect(ARect);
  if not gFluentStyleEnabled then Exit;

  Metrics := FluentMetrics;
  // The mockup places the tab strip flush with the panel's top edge and
  // the footer flush with its bottom edge. Only horizontal content needs
  // clearance from the rounded side corners.
  InsetX := Metrics.PanelRadiusX;
  InsetY := 0;
  Inc(ARect.Left, InsetX);
  Inc(ARect.Top, InsetY);
  Dec(ARect.Right, InsetX);
  Dec(ARect.Bottom, InsetY);
  if ARect.Right < ARect.Left then
    ARect.Right := ARect.Left;
  if ARect.Bottom < ARect.Top then
    ARect.Bottom := ARect.Top;
end;

procedure TFluentPanel.Paint;
var
  FluentColors: TFluentPalette;
  FluentSizes: TFluentMetrics;
  BorderColor, OldBrushColor, OldPenColor: TColor;
  OldBrushStyle: TBrushStyle;
  OldPenStyle: TPenStyle;
  OldPenWidth: Integer;
begin
  OldBrushColor := Canvas.Brush.Color;
  OldBrushStyle := Canvas.Brush.Style;
  OldPenColor := Canvas.Pen.Color;
  OldPenStyle := Canvas.Pen.Style;
  OldPenWidth := Canvas.Pen.Width;
  try
    if not gFluentStyleEnabled then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := Color;
      Canvas.FillRect(ClientRect);
      Exit;
    end;

    FluentColors := FluentCurrentPalette;

    // Expose the window background in the corners outside the rounded
    // panel surface. The parent host must use the same background palette.
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := FluentColors.Background;
    Canvas.FillRect(ClientRect);

    if FFluentActive then
      BorderColor := FluentColors.Accent
    else
      BorderColor := FluentColors.Border;

    FluentSizes := FluentMetrics;
    FluentDrawRoundedSurface(Canvas, Rect(0, 0, ClientWidth - 1, ClientHeight - 1),
      FluentColors.Panel, BorderColor, FluentSizes.PanelRadiusX,
      FluentSizes.PanelRadiusY, FluentSizes.BorderWidth);
  finally
    Canvas.Brush.Color := OldBrushColor;
    Canvas.Brush.Style := OldBrushStyle;
    Canvas.Pen.Color := OldPenColor;
    Canvas.Pen.Style := OldPenStyle;
    Canvas.Pen.Width := OldPenWidth;
  end;
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
