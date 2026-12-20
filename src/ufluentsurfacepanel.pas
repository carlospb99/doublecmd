{
  Double Commander
  -------------------------------------------------------------------------
  Native Fluent surface host for LCL child controls.
}
unit uFluentSurfacePanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, Controls, LCLIntf;

type
  TFluentSurfacePanel = class(TCustomControl)
  protected
    procedure Paint; override;
  public
    constructor Create(TheOwner: TComponent); override;
  published
    property Align;
    property Anchors;
    property AutoSize;
    property BorderSpacing;
    property ClientHeight;
    property ClientWidth;
    property ChildSizing;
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
    property OnMouseUp;
    property OnResize;
  end;

implementation

constructor TFluentSurfacePanel.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  ControlStyle := ControlStyle + [csAcceptsControls, csOpaque];
  DoubleBuffered := True;
  ParentColor := False;
  Color := clBtnFace;
end;

procedure TFluentSurfacePanel.Paint;
var
  OldBrushColor: TColor;
  OldBrushStyle: TBrushStyle;
begin
  OldBrushColor := Canvas.Brush.Color;
  OldBrushStyle := Canvas.Brush.Style;
  try
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);
  finally
    Canvas.Brush.Color := OldBrushColor;
    Canvas.Brush.Style := OldBrushStyle;
  end;
end;

initialization
  RegisterClass(TFluentSurfacePanel);

finalization
  UnRegisterClass(TFluentSurfacePanel);

end.
