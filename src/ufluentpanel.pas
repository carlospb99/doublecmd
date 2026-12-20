unit uFluentPanel;

{$mode objfpc}{$H+}

interface

uses
  Classes, Graphics, ExtCtrls, LCLIntf, Math, uGlobs;

type
  TFluentPanel = class(TPanel)
  private
    FFluentActive: Boolean;
    procedure SetFluentActive(AValue: Boolean);
  protected
    procedure Paint; override;
  public
    property FluentActive: Boolean read FFluentActive write SetFluentActive;
  end;

implementation

procedure TFluentPanel.SetFluentActive(AValue: Boolean);
begin
  if FFluentActive = AValue then Exit;
  FFluentActive := AValue;
  Invalidate;
end;

procedure TFluentPanel.Paint;
var
  OldStyle: TBrushStyle;
  OldWidth: Integer;
begin
  inherited Paint;
  if not gFluentStyleEnabled then Exit;
  OldStyle := Canvas.Brush.Style;
  OldWidth := Canvas.Pen.Width;
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := Max(1, ScaleX(1, 96));
  if FFluentActive then
    Canvas.Pen.Color := clHighlight
  else
    Canvas.Pen.Color := cl3DLight;
  Canvas.RoundRect(0, 0, ClientWidth - 1, ClientHeight - 1,
                   ScaleX(10, 96), ScaleY(10, 96));
  Canvas.Brush.Style := OldStyle;
  Canvas.Pen.Width := OldWidth;
end;

initialization
  RegisterClass(TFluentPanel);

finalization
  UnRegisterClass(TFluentPanel);

end.
