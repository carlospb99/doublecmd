unit uFluentSearchBox;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, StdCtrls, Graphics, LCLType,
  uFluentStyle, uFluentRenderer, uFluentTheme;

type
  TFluentSearchEvent = procedure(Sender: TObject; const AText: String) of object;

  TFluentSearchBox = class(TCustomControl)
  private
    FEdit: TEdit;
    FPlaceholder: TLabel;
    FOnSearch: TFluentSearchEvent;
    FFocused: Boolean;
    function GetText: String;
    procedure SetText(const AValue: String);
    procedure EditChange(Sender: TObject);
    procedure EditEnter(Sender: TObject);
    procedure EditExit(Sender: TObject);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure PlaceholderClick(Sender: TObject);
    procedure LayoutChildren;
  protected
    procedure Paint; override;
    procedure Resize; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure UpdateTheme;
    property Text: String read GetText write SetText;
    property Edit: TEdit read FEdit;
  published
    property OnSearch: TFluentSearchEvent read FOnSearch write FOnSearch;
    property Align;
    property Anchors;
    property BorderSpacing;
    property Enabled;
    property Visible;
    property Hint;
    property ShowHint;
    property TabOrder;
    property TabStop;
  end;

implementation

constructor TFluentSearchBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csAcceptsControls, csOpaque];
  TabStop := False;
  Width := FluentMetrics.SearchFieldWidth;
  Height := FluentMetrics.ToolbarHeight;

  FEdit := TEdit.Create(Self);
  FEdit.AutoSize := False;
  FEdit.Parent := Self;
  FEdit.BorderStyle := bsNone;
  FEdit.ParentColor := False;
  FEdit.ParentFont := False;
  FEdit.TabOrder := 0;
  FEdit.OnChange := @EditChange;
  FEdit.OnEnter := @EditEnter;
  FEdit.OnExit := @EditExit;
  FEdit.OnKeyDown := @EditKeyDown;

  FPlaceholder := TLabel.Create(Self);
  FPlaceholder.Parent := Self;
  FPlaceholder.AutoSize := False;
  FPlaceholder.Transparent := True;
  FPlaceholder.ParentFont := False;
  FPlaceholder.Cursor := crIBeam;
  FPlaceholder.Caption := 'Buscar en esta carpeta';
  FPlaceholder.OnClick := @PlaceholderClick;

  UpdateTheme;
  LayoutChildren;
end;

function TFluentSearchBox.GetText: String;
begin
  Result := FEdit.Text;
end;

procedure TFluentSearchBox.SetText(const AValue: String);
begin
  FEdit.Text := AValue;
  FPlaceholder.Visible := FEdit.Text = '';
end;

procedure TFluentSearchBox.EditChange(Sender: TObject);
begin
  FPlaceholder.Visible := FEdit.Text = '';
end;

procedure TFluentSearchBox.EditEnter(Sender: TObject);
begin
  FFocused := True;
  Invalidate;
end;

procedure TFluentSearchBox.EditExit(Sender: TObject);
begin
  FFocused := False;
  Invalidate;
end;

procedure TFluentSearchBox.EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    if (FEdit.Text <> '') and Assigned(FOnSearch) then
      FOnSearch(Self, FEdit.Text);
  end
  else if Key = VK_ESCAPE then
  begin
    FEdit.Clear;
    Key := 0;
  end;
end;

procedure TFluentSearchBox.PlaceholderClick(Sender: TObject);
begin
  FEdit.SetFocus;
end;

procedure TFluentSearchBox.LayoutChildren;
var
  Metrics: TFluentMetrics;
  FieldTop, EditLeft, EditTop, EditWidth: Integer;
begin
  if not Assigned(FEdit) then Exit;
  Metrics := FluentMetrics;
  FieldTop := (ClientHeight - Metrics.SearchFieldHeight) div 2;
  EditLeft := Metrics.SearchIconLeftPadding + Metrics.SearchIconSize + Metrics.SearchTextGap;
  EditTop := FieldTop + (Metrics.SearchFieldHeight - Metrics.SearchEditHeight) div 2;
  EditWidth := Max(0, ClientWidth - EditLeft - Metrics.SearchTextRightPadding);
  FEdit.SetBounds(EditLeft, EditTop, EditWidth, Metrics.SearchEditHeight);
  FPlaceholder.SetBounds(EditLeft, EditTop, EditWidth, Metrics.SearchEditHeight);
  FPlaceholder.Visible := FEdit.Text = '';
end;

procedure TFluentSearchBox.Resize;
begin
  inherited Resize;
  LayoutChildren;
end;

procedure TFluentSearchBox.UpdateTheme;
var
  Palette: TFluentPalette;
begin
  Palette := FluentCurrentPalette;
  FEdit.Color := Palette.Button;
  FluentApplyFont(FEdit.Font, ffrSecondary);
  FEdit.Font.Color := Palette.Text;
  FluentApplyFont(FPlaceholder.Font, ffrSecondary);
  FPlaceholder.Font.Color := Palette.SecondaryText;
  LayoutChildren;
  Invalidate;
end;

procedure TFluentSearchBox.Paint;
var
  Metrics: TFluentMetrics;
  Palette: TFluentPalette;
  FieldRect: TRect;
  IconLeft, IconTop: Integer;
  OldPenColor, OldBrushColor: TColor;
  OldPenWidth: Integer;
  OldPenStyle: TPenStyle;
  OldBrushStyle: TBrushStyle;
  FieldBorderColor: TColor;
begin
  Metrics := FluentMetrics;
  Palette := FluentCurrentPalette;
  OldPenColor := Canvas.Pen.Color;
  OldPenWidth := Canvas.Pen.Width;
  OldPenStyle := Canvas.Pen.Style;
  OldBrushColor := Canvas.Brush.Color;
  OldBrushStyle := Canvas.Brush.Style;
  try
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := Palette.Background;
    Canvas.FillRect(ClientRect);
    FieldRect := Rect(0, (ClientHeight - Metrics.SearchFieldHeight) div 2,
      ClientWidth, (ClientHeight + Metrics.SearchFieldHeight) div 2);
    FieldBorderColor := Palette.Border;
    if FFocused then
      FieldBorderColor := Palette.Accent;
    FluentDrawRoundedSurface(Canvas, FieldRect, Palette.Button, FieldBorderColor,
      Metrics.SearchFieldRadius, Metrics.SearchFieldRadius, FluentScaleX(1));

    Canvas.Pen.Color := Palette.SecondaryText;
    Canvas.Pen.Width := FluentScaleX(1);
    Canvas.Pen.Style := psSolid;
    Canvas.Brush.Style := bsClear;
    IconLeft := Metrics.SearchIconLeftPadding;
    IconTop := (ClientHeight - Metrics.SearchIconSize) div 2;
    Canvas.Ellipse(IconLeft, IconTop, IconLeft + Metrics.SearchIconSize - FluentScaleX(2),
      IconTop + Metrics.SearchIconSize - FluentScaleX(2));
    Canvas.MoveTo(IconLeft + Metrics.SearchIconSize - FluentScaleX(4),
      IconTop + Metrics.SearchIconSize - FluentScaleX(4));
    Canvas.LineTo(IconLeft + Metrics.SearchIconSize, IconTop + Metrics.SearchIconSize);
  finally
    Canvas.Pen.Color := OldPenColor;
    Canvas.Pen.Width := OldPenWidth;
    Canvas.Pen.Style := OldPenStyle;
    Canvas.Brush.Style := OldBrushStyle;
    Canvas.Brush.Color := OldBrushColor;
  end;
end;

end.
