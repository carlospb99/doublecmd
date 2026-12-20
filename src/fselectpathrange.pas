{
   Double Commander
   -------------------------------------------------------------------------
   Multi-Rename path range selector dialog window

   Copyright (C) 2007-2020 Alexander Koblov (alexx2000@mail.ru)

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 2 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program. If not, see <http://www.gnu.org/licenses/>.
}

unit fSelectPathRange;

{$mode objfpc}{$H+}

interface

uses
  //Lazarus, Free-Pascal, etc.
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ButtonPanel, Buttons, ExtCtrls,

  //DC
  uOSForms, LMessages;

type
  { TfrmSelectPathRange }

  TfrmSelectPathRange = class(TModalForm)
    lblSelectDirectories: TLabel;
    lbDirectories: TListBox;
    pnlChoices: TPanel;
    gbCountFrom: TGroupBox;
    rbFirstFromStart: TRadioButton;
    rbFirstFromEnd: TRadioButton;
    edSeparator: TLabeledEdit;
    lblResult: TLabel;
    lblValueToReturn: TLabel;
    ButtonPanel: TButtonPanel;
    procedure FormCreate(Sender: TObject);
    procedure edtSelectTextKeyUp(Sender: TObject; var {%H-}Key: word; {%H-}Shift: TShiftState);
    procedure edtSelectTextMouseUp(Sender: TObject; {%H-}Button: TMouseButton; {%H-}Shift: TShiftState; {%H-}X, {%H-}Y: integer);
    procedure lbDirectoriesSelectionChange(Sender: TObject; {%H-}User: boolean);
    procedure SomethingChange(Sender: TObject);
  private
    FPrefix: string;
    procedure ResfreshHint;
    procedure ApplyFluentRangeDialogTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  public
    property Prefix: string read FPrefix write FPrefix;
  end;

function ShowSelectPathRangeDlg(TheOwner: TCustomForm; const ACaption, AText, sPrefix: string; var sResultingMaskValue: string): boolean;

implementation

{$R *.lfm}

uses
  //Lazarus, Free-Pascal, etc.

  //DC
  uGlobs, uFluentTheme, uFluentStyle;

{ TfrmSelectPathRange }

{ TfrmSelectPathRange.FormCreate }
procedure TfrmSelectPathRange.ApplyFluentRangeDialogTheme(AControl: TControl);
var
ChildIndex: Integer;
begin
if AControl is TPanel then
begin
TPanel(AControl).ParentColor := False;
TPanel(AControl).Color := FluentCurrentPalette.Background;
end
else if AControl is TLabel then
begin
TLabel(AControl).ParentFont := False;
FluentApplyFont(TLabel(AControl).Font, ffrSecondary);
TLabel(AControl).Font.Color := FluentCurrentPalette.Text;
end
else if AControl is TEdit then
begin
TEdit(AControl).ParentColor := False;
TEdit(AControl).Color := FluentCurrentPalette.Button;
TEdit(AControl).ParentFont := False;
FluentApplyFont(TEdit(AControl).Font, ffrSecondary);
TEdit(AControl).Font.Color := FluentCurrentPalette.Text;
end
else if AControl is TRadioButton then
begin
TRadioButton(AControl).ParentFont := False;
FluentApplyFont(TRadioButton(AControl).Font, ffrSecondary);
TRadioButton(AControl).Font.Color := FluentCurrentPalette.Text;
end
else if AControl is TCheckBox then
begin
TCheckBox(AControl).ParentFont := False;
FluentApplyFont(TCheckBox(AControl).Font, ffrSecondary);
TCheckBox(AControl).Font.Color := FluentCurrentPalette.Text;
end
else if AControl is TButton then
begin
TButton(AControl).ParentFont := False;
FluentApplyFont(TButton(AControl).Font, ffrSecondary);
TButton(AControl).Font.Color := FluentCurrentPalette.Text;
TButton(AControl).Color := FluentCurrentPalette.Button;
end;

if AControl is TWinControl then
for ChildIndex := 0 to TWinControl(AControl).ControlCount - 1 do
ApplyFluentRangeDialogTheme(TWinControl(AControl).Controls[ChildIndex]);
end;


procedure TfrmSelectPathRange.CMThemeChanged(var Message: TLMessage);
begin
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentRangeDialogTheme(Self);
  end;
end;

procedure TfrmSelectPathRange.FormCreate(Sender: TObject);

begin
  InitPropStorage(Self);
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentRangeDialogTheme(Self);
  end;
end;

{ TfrmSelectPathRange.edtSelectTextKeyUp }
procedure TfrmSelectPathRange.edtSelectTextKeyUp(Sender: TObject; var Key: word; Shift: TShiftState);
begin
  SomethingChange(Sender);
end;

{ TfrmSelectPathRange.edtSelectTextMouseUp }
procedure TfrmSelectPathRange.edtSelectTextMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
begin
  SomethingChange(Sender);
end;

{ TfrmSelectPathRange.lbDirectoriesSelectionChange }
procedure TfrmSelectPathRange.lbDirectoriesSelectionChange(Sender: TObject; User: boolean);
begin
  SomethingChange(Sender);
end;

{ TfrmSelectPathRange.SomethingChange }
procedure TfrmSelectPathRange.SomethingChange(Sender: TObject);
begin
  ResfreshHint;
end;

{ TfrmSelectPathRange.ResfreshHint }
procedure TfrmSelectPathRange.ResfreshHint;
var
  sTempo: string;
  iSeeker: integer;
begin
  rbFirstFromEnd.Checked := not rbFirstFromStart.Checked;
  sTempo := '';
  for iSeeker := 0 to pred(lbDirectories.Items.Count) do
    if lbDirectories.Selected[iSeeker] then
    begin
      if sTempo <> '' then sTempo += edSeparator.Text;
      if rbFirstFromStart.Checked then
        sTempo += '[' + Prefix + IntToStr(iSeeker) + ']'
      else
        sTempo += '[' + Prefix + '-' + IntToStr(lbDirectories.Items.Count - iSeeker) + ']';
    end;

  lblValueToReturn.Caption := sTempo;
end;

{ ShowSelectPathRangeDlg }
function ShowSelectPathRangeDlg(TheOwner: TCustomForm; const ACaption, AText, sPrefix: string; var sResultingMaskValue: string): boolean;
var
  Directories: TStringArray;
  sDirectory: string;
begin
  with TfrmSelectPathRange.Create(TheOwner) do
    try
      Result := False;

      rbFirstFromEnd.Checked := not rbFirstFromStart.Checked;
      edSeparator.Text := gMulRenPathRangeSeparator;

      Caption := ACaption;
      Directories := (Trim(AText)).Split([PathDelim]);
      for sDirectory in Directories do
        lbDirectories.Items.Add(sDirectory);
      Prefix := sPrefix;

      if ShowModal = mrOk then
      begin
        if lblValueToReturn.Caption <> '' then
        begin
          gMulRenPathRangeSeparator := edSeparator.Text;
          sResultingMaskValue := lblValueToReturn.Caption;
          Result := True;
        end;
      end;

    finally
      Free;
    end;
end;



end.

