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
  InsetX := Metrics.PanelRadiusX;
  InsetY := Metrics.PanelRadiusY;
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
  BorderColor: TColor;
begin
  if not gFluentStyleEnabled then
  begin
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);
    Exit;
  end;

  FluentColors := FluentCurrentPalette;

  // The parent container uses the Fluent panel surface color too.
  // Paint the rounded corners with that same color so the control's
  // rectangular background does not show through around the rounded surface.
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := FluentColors.Panel;
  Canvas.FillRect(ClientRect);

  if FFluentActive then
    BorderColor := FluentColors.Accent
  else
    BorderColor := FluentColors.Border;

  FluentSizes := FluentMetrics;
  FluentDrawRoundedSurface(Canvas, Rect(0, 0, ClientWidth - 1, ClientHeight - 1),
    FluentColors.Panel, BorderColor, FluentSizes.PanelRadiusX,
    FluentSizes.PanelRadiusY, FluentSizes.BorderWidth);
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
