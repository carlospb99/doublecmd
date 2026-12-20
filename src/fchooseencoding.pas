unit fChooseEncoding;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ButtonPanel, StdCtrls, ExtCtrls;

type

  { TfrmChooseEncoding }

  TfrmChooseEncoding = class(TForm)
    ButtonPanel: TButtonPanel;
    ScrollBox: TScrollBox;
    procedure FormCreate(Sender: TObject);
    procedure CheckBoxChange(Sender: TObject);
  private
    FList: TStrings;
  public
    constructor Create(TheOwner: TComponent; AList: TStrings); reintroduce;
    destructor Destroy; override;
  end;

function ChooseEncoding(TheOwner: TComponent; AList: TStrings): Boolean;

implementation

uses
  uConvEncoding, uFluentTheme, uFluentStyle, uGlobs;

function ChooseEncoding(TheOwner: TComponent; AList: TStrings): Boolean;
begin
  with TfrmChooseEncoding.Create(TheOwner, AList) do
  try
    Result:= (ShowModal = mrOK);
    if Result then AList.Assign(FList);
  finally
    Free;
  end;
end;

{$R *.lfm}

{ TfrmChooseEncoding }

procedure TfrmChooseEncoding.CheckBoxChange(Sender: TObject);
begin
  with TCheckBox(Sender) do
  begin
    FList.Objects[Tag]:= TObject(PtrInt(Checked));
  end;
end;

constructor TfrmChooseEncoding.Create(TheOwner: TComponent; AList: TStrings);
begin
  inherited Create(TheOwner);
  FList:= TStringList.Create;
  FList.Assign(AList);
end;

destructor TfrmChooseEncoding.Destroy;
begin
  inherited Destroy;
  FList.Free;
end;

procedure TfrmChooseEncoding.FormCreate(Sender: TObject);
var
  Index: Integer;
  CheckBox: TCheckBox;
  procedure ApplyFluentEncodingTheme(AControl: TControl);
  var
    I: Integer;
  begin
    if AControl is TScrollBox then
    begin
      TScrollBox(AControl).ParentColor:= False;
      TScrollBox(AControl).Color:= FluentCurrentPalette.BackgroundSecondary;
    end
    else if AControl is TCheckBox then
    begin
      TCheckBox(AControl).ParentFont:= False;
      FluentApplyFont(TCheckBox(AControl).Font, ffrSecondary);
      TCheckBox(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TButton then
    begin
      TButton(AControl).ParentFont:= False;
      FluentApplyFont(TButton(AControl).Font, ffrSecondary);
      TButton(AControl).Font.Color:= FluentCurrentPalette.Text;
      TButton(AControl).Color:= FluentCurrentPalette.Button;
    end;
    if AControl is TWinControl then
      for I:= 0 to TWinControl(AControl).ControlCount - 1 do
        ApplyFluentEncodingTheme(TWinControl(AControl).Controls[I]);
  end;
begin
  for Index:= 0 to FList.Count - 1 do
  begin
    CheckBox:= TCheckBox.Create(Self);
    CheckBox.Parent:= ScrollBox;
    CheckBox.Caption:= FList[Index];
    CheckBox.Tag:= Index;
    CheckBox.OnChange:= @CheckBoxChange;
    CheckBox.Checked:= Boolean(PtrInt(FList.Objects[Index]));
  end;
  if gFluentStyleEnabled then
  begin
    ParentColor:= False;
    Color:= FluentCurrentPalette.Background;
    ApplyFluentEncodingTheme(Self);
  end;
end;

end.

