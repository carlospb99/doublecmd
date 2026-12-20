unit uFluentPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, Controls, LCLIntf, uGlobs, uFluentTheme, uFluentStyle
  {$IF DEFINED(DARKWIN)}, uDarkStyle {$ENDIF};

type
  TFluentPanel = class(TCustomControl)
  private
    FFluentActive: Boolean;
    procedure SetFluentActive(AValue: Boolean);
  protected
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

  {$IF DEFINED(DARKWIN)}
  if DarkStyle then
    FluentColors := FluentPalette(ftmDark)
  else
    FluentColors := FluentPalette(ftmLight);
  {$ELSE}
  FluentColors := FluentPalette(ftmLight);
  {$ENDIF}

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
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
