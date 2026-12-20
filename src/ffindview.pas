{
   Seksi Commander
   ----------------------------
   Find dialog for Viewer

   Licence  : GNU GPL v 2.0
   Author   : radek.cervinka@centrum.cz

   contributors:


}

unit fFindView;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, Buttons, KASButtonPanel,
  uOSForms, LMessages;

type

  { TfrmFindView }

  TfrmFindView = class(TModalForm)
    cbDataToFind: TComboBox;
    btnFind: TBitBtn;
    btnClose: TBitBtn;
    cbCaseSens: TCheckBox;
    cbBackwards: TCheckBox;
    chkHex: TCheckBox;
    cbRegExp: TCheckBox;
    KASButtonPanel: TKASButtonPanel;
    procedure cbBackwardsChange(Sender: TObject);
    procedure cbRegExpChange(Sender: TObject);
    procedure chkHexChange(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btnFindClick(Sender: TObject);
    procedure cbDataToFindKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    function GetTextSearchOptions: UIntPtr;
    procedure ApplyFluentFindViewTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  public
    { Public declarations }
  end;


implementation

{$R *.lfm}

uses
  LCLProc, LCLType, uFindFiles, uDCUtils, uGlobs, uFluentTheme, uFluentStyle;

procedure TfrmFindView.ApplyFluentFindViewTheme(AControl: TControl);
  var
    ChildIndex: Integer;
  begin
    if AControl is TLabel then
    begin
      TLabel(AControl).ParentFont := False;
      FluentApplyFont(TLabel(AControl).Font, ffrSecondary);
      TLabel(AControl).Font.Color := FluentCurrentPalette.Text;
    end
    else if AControl is TComboBox then
    begin
      TComboBox(AControl).ParentColor := False;
      TComboBox(AControl).Color := FluentCurrentPalette.Button;
      TComboBox(AControl).ParentFont := False;
      FluentApplyFont(TComboBox(AControl).Font, ffrSecondary);
      TComboBox(AControl).Font.Color := FluentCurrentPalette.Text;
    end
    else if AControl is TCheckBox then
    begin
      TCheckBox(AControl).ParentFont := False;
      FluentApplyFont(TCheckBox(AControl).Font, ffrSecondary);
      TCheckBox(AControl).Font.Color := FluentCurrentPalette.Text;
    end
    else if AControl is TBitBtn then
    begin
      TBitBtn(AControl).ParentFont := False;
      FluentApplyFont(TBitBtn(AControl).Font, ffrSecondary);
      TBitBtn(AControl).Font.Color := FluentCurrentPalette.Text;
    end;
    if AControl is TWinControl then
      for ChildIndex := 0 to TWinControl(AControl).ControlCount - 1 do
        ApplyFluentFindViewTheme(TWinControl(AControl).Controls[ChildIndex]);
  end;

procedure TfrmFindView.FormShow(Sender: TObject);
begin
  if cbDataToFind.Text = EmptyStr then
    begin
      if cbDataToFind.Items.Count > 0 then
        cbDataToFind.Text:= cbDataToFind.Items[0];
    end;
  cbDataToFind.SelectAll;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentFindViewTheme(Self);
  end;
end;

procedure TfrmFindView.CMThemeChanged(var Message: TLMessage);
begin
  inherited;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentFindViewTheme(Self);
  end;
end;

procedure TfrmFindView.chkHexChange(Sender: TObject);
begin
  if not chkHex.Checked then
    cbCaseSens.Checked:= Boolean(cbCaseSens.Tag)
  else begin
    cbCaseSens.Tag:= Integer(cbCaseSens.Checked);
    cbCaseSens.Checked:= True;
  end;
  cbCaseSens.Enabled:= not chkHex.Checked;
end;

procedure TfrmFindView.FormActivate(Sender: TObject);
begin
  cbDataToFind.SetFocus;
end;

procedure TfrmFindView.cbBackwardsChange(Sender: TObject);
begin
  if cbBackwards.Checked then cbRegExp.Checked:= False
end;

procedure TfrmFindView.cbRegExpChange(Sender: TObject);
begin
  if cbRegExp.Checked then cbBackwards.Checked:= False;
end;

procedure TfrmFindView.btnFindClick(Sender: TObject);
begin
  InsertFirstItem(cbDataToFind.Text, cbDataToFind, GetTextSearchOptions);
  ModalResult:= mrOk;
end;

procedure TfrmFindView.cbDataToFindKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_Down) and (cbDataToFind.Items.Count > 0) then
    cbDataToFind.DroppedDown:= True;
  if Key = 13 then
  begin
    Key:= 0;
    btnFind.Click;
  end;
  if Key = 27 then
  begin
    Key:= 0;
    ModalResult:= mrCancel;
  end;
end;

function TfrmFindView.GetTextSearchOptions: UIntPtr;
var
  Options: TTextSearchOptions absolute Result;
begin
  Result:= 0;
  if cbCaseSens.Checked then
    Include(Options, tsoMatchCase);
  if cbRegExp.Checked then
    Include(Options, tsoRegExpr);
  if chkHex.Checked then
    Include(Options, tsoHex);
end;

end.
