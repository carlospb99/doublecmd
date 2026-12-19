{
   Double Commander
   -------------------------------------------------------------------------
   File operations options page

   Copyright (C) 2006-2021 Alexander Koblov (alexx2000@mail.ru)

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

unit fOptionsFileOperations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StdCtrls, Spin, ExtCtrls, KASComboBox, DividerBevel,
  fOptionsFrame;

type

  { TfrmOptionsFileOperations }

  TfrmOptionsFileOperations = class(TOptionsEditor)
    bvlConfirmations: TDividerBevel;
    cbDeleteHiddenSystemConfirmation: TCheckBox;
    cbDeleteToTrash: TCheckBox;
    cbDeleteReadOnlyConfirmation: TCheckBox;
    cbDropReadOnlyFlag: TCheckBox;
    cbProcessComments: TCheckBox;
    cbRenameSelOnlyName: TCheckBox;
    cbShowCopyTabSelectPanel: TCheckBox;
    cbSkipFileOpError: TCheckBox;
    cbProgressKind: TComboBoxAutoWidth;
    cbCopyConfirmation: TCheckBox;
    cbMoveConfirmation: TCheckBox;
    cbDeleteConfirmation: TCheckBox;
    cbDeleteToTrashConfirmation: TCheckBox;
    cbVerifyChecksumConfirmation: TCheckBox;
    cbTestArchiveConfirmation: TCheckBox;
    cmbTypeOfDuplicatedRename: TComboBoxAutoWidth;
    edtBufferSize: TEdit;
    edtHashBufferSize: TEdit;
    gbUserInterface: TGroupBox;
    gbExecutingOperations: TGroupBox;
    lblHashBufferSize: TLabel;
    lblTypeOfDuplicatedRename: TLabel;
    lblBufferSize: TLabel;
    lblProgressKind: TLabel;
    lblWipePassNumber: TLabel;
    seWipePassNumber: TSpinEdit;
    procedure cbDeleteToTrashChange(Sender: TObject);
  private
    FLoading: Boolean;
  protected
    procedure Init; override;
    procedure Load; override;
    function Save: TOptionsEditorSaveFlags; override;
  public
    constructor Create(TheOwner: TComponent); override;
    class function GetIconIndex: Integer; override;
    class function GetTitle: String; override;
  end;

implementation

{$R *.lfm}

uses
  DCStrUtils, uGlobs, uLng, fOptionsHotkeys;

{ TfrmOptionsFileOperations }

class function TfrmOptionsFileOperations.GetIconIndex: Integer;
begin
  Result := 8;
end;

class function TfrmOptionsFileOperations.GetTitle: String;
begin
  Result := rsOptionsEditorFileOperations;
end;

procedure TfrmOptionsFileOperations.Init;
begin
  Font.Name := 'Segoe UI';
  Font.Height := -13;
  gbUserInterface.Font.Name := 'Segoe UI';
  gbExecutingOperations.Font.Name := 'Segoe UI';
  cbDeleteHiddenSystemConfirmation.Font.Name := 'Segoe UI';
  cbDeleteToTrash.Font.Name := 'Segoe UI';
  cbDeleteReadOnlyConfirmation.Font.Name := 'Segoe UI';
  cbDropReadOnlyFlag.Font.Name := 'Segoe UI';
  cbProcessComments.Font.Name := 'Segoe UI';
  cbRenameSelOnlyName.Font.Name := 'Segoe UI';
  cbShowCopyTabSelectPanel.Font.Name := 'Segoe UI';
  cbSkipFileOpError.Font.Name := 'Segoe UI';
  cbCopyConfirmation.Font.Name := 'Segoe UI';
  cbMoveConfirmation.Font.Name := 'Segoe UI';
  cbDeleteConfirmation.Font.Name := 'Segoe UI';
  cbDeleteToTrashConfirmation.Font.Name := 'Segoe UI';
  cbVerifyChecksumConfirmation.Font.Name := 'Segoe UI';
  cbTestArchiveConfirmation.Font.Name := 'Segoe UI';
  cbProgressKind.Font.Name := 'Segoe UI';
  cmbTypeOfDuplicatedRename.Font.Name := 'Segoe UI';
  edtBufferSize.Font.Name := 'Segoe UI';
  edtHashBufferSize.Font.Name := 'Segoe UI';
  lblHashBufferSize.Font.Name := 'Segoe UI';
  lblTypeOfDuplicatedRename.Font.Name := 'Segoe UI';
  lblBufferSize.Font.Name := 'Segoe UI';
  lblProgressKind.Font.Name := 'Segoe UI';
  lblWipePassNumber.Font.Name := 'Segoe UI';
  seWipePassNumber.Font.Name := 'Segoe UI';
  if Assigned(gColors.FilePanel) then
  begin
    Color := gColors.FilePanel^.BackColor;
    Font.Color := gColors.FilePanel^.ForeColor;
    gbUserInterface.Color := gColors.FilePanel^.BackColor;
    gbUserInterface.Font.Color := gColors.FilePanel^.ForeColor;
    gbExecutingOperations.Color := gColors.FilePanel^.BackColor;
    gbExecutingOperations.Font.Color := gColors.FilePanel^.ForeColor;
    edtBufferSize.Color := gColors.FilePanel^.BackColor;
    edtBufferSize.Font.Color := gColors.FilePanel^.ForeColor;
    edtHashBufferSize.Color := gColors.FilePanel^.BackColor;
    edtHashBufferSize.Font.Color := gColors.FilePanel^.ForeColor;
    cbProgressKind.Color := gColors.FilePanel^.BackColor;
    cbProgressKind.Font.Color := gColors.FilePanel^.ForeColor;
    cmbTypeOfDuplicatedRename.Color := gColors.FilePanel^.BackColor;
    cmbTypeOfDuplicatedRename.Font.Color := gColors.FilePanel^.ForeColor;
    seWipePassNumber.Color := gColors.FilePanel^.BackColor;
    seWipePassNumber.Font.Color := gColors.FilePanel^.ForeColor;
    cbDeleteHiddenSystemConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbDeleteToTrash.Font.Color := gColors.FilePanel^.ForeColor;
    cbDeleteReadOnlyConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbDropReadOnlyFlag.Font.Color := gColors.FilePanel^.ForeColor;
    cbProcessComments.Font.Color := gColors.FilePanel^.ForeColor;
    cbRenameSelOnlyName.Font.Color := gColors.FilePanel^.ForeColor;
    cbShowCopyTabSelectPanel.Font.Color := gColors.FilePanel^.ForeColor;
    cbSkipFileOpError.Font.Color := gColors.FilePanel^.ForeColor;
    cbCopyConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbMoveConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbDeleteConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbDeleteToTrashConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbVerifyChecksumConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    cbTestArchiveConfirmation.Font.Color := gColors.FilePanel^.ForeColor;
    lblHashBufferSize.Font.Color := gColors.FilePanel^.ForeColor;
    lblTypeOfDuplicatedRename.Font.Color := gColors.FilePanel^.ForeColor;
    lblBufferSize.Font.Color := gColors.FilePanel^.ForeColor;
    lblProgressKind.Font.Color := gColors.FilePanel^.ForeColor;
    lblWipePassNumber.Font.Color := gColors.FilePanel^.ForeColor;
  end;
  ParseLineToList(rsOptFileOperationsProgressKind, cbProgressKind.Items);
  ParseLineToList(rsOptTypeOfDuplicatedRename, cmbTypeOfDuplicatedRename.Items);
end;

procedure TfrmOptionsFileOperations.cbDeleteToTrashChange(Sender: TObject);
var
  HotkeysEditor: TOptionsEditor;
begin
  if not FLoading then
  begin
    HotkeysEditor := OptionsDialog.GetEditor(TfrmOptionsHotkeys);
    if Assigned(HotkeysEditor) then
      (HotkeysEditor as TfrmOptionsHotkeys).AddDeleteWithShiftHotkey(cbDeleteToTrash.Checked);
  end;
end;

procedure TfrmOptionsFileOperations.Load;
begin
  FLoading := True;

  edtBufferSize.Text               := IntToStr(gCopyBlockSize div 1024);
  edtHashBufferSize.Text           := IntToStr(gHashBlockSize div 1024);
  cbSkipFileOpError.Checked        := gSkipFileOpError;
  cbDropReadOnlyFlag.Checked       := gDropReadOnlyFlag;
  seWipePassNumber.Value           := gWipePassNumber;
  cbProcessComments.Checked        := gProcessComments;
  cbShowCopyTabSelectPanel.Checked := gShowCopyTabSelectPanel;
  cbDeleteToTrash.Checked          := gUseTrash;
  cbRenameSelOnlyName.Checked      := gRenameSelOnlyName;

  case gFileOperationsProgressKind of
    fopkSeparateWindow:           cbProgressKind.ItemIndex := 0;
    fopkSeparateWindowMinimized:  cbProgressKind.ItemIndex := 1;
    fopkOperationsPanel:          cbProgressKind.ItemIndex := 2;
  end;

  cbCopyConfirmation.Checked               := focCopy in gFileOperationsConfirmations;
  cbMoveConfirmation.Checked               := focMove in gFileOperationsConfirmations;
  cbDeleteConfirmation.Checked             := focDelete in gFileOperationsConfirmations;
  cbDeleteToTrashConfirmation.Checked      := focDeleteToTrash in gFileOperationsConfirmations;
  cbDeleteReadOnlyConfirmation.Checked     := focDeleteReadOnly in gFileOperationsConfirmations;
  cbDeleteHiddenSystemConfirmation.Checked := focDeleteHiddenSystem in gFileOperationsConfirmations;
  cbVerifyChecksumConfirmation.Checked     := focVerifyChecksum in gFileOperationsConfirmations;
  cbTestArchiveConfirmation.Checked        := focTestArchive in gFileOperationsConfirmations;
  cmbTypeOfDuplicatedRename.ItemIndex      := Integer(gTypeOfDuplicatedRename);

  FLoading := False;
end;

function TfrmOptionsFileOperations.Save: TOptionsEditorSaveFlags;
begin
  Result := [];

  gCopyBlockSize          := StrToIntDef(edtBufferSize.Text, gCopyBlockSize div 1024) * 1024;
  gHashBlockSize          := StrToIntDef(edtHashBufferSize.Text, gHashBlockSize div 1024) * 1024;
  gSkipFileOpError        := cbSkipFileOpError.Checked;
  gDropReadOnlyFlag       := cbDropReadOnlyFlag.Checked;
  gWipePassNumber         := seWipePassNumber.Value;
  gProcessComments        := cbProcessComments.Checked;
  gShowCopyTabSelectPanel := cbShowCopyTabSelectPanel.Checked;
  gUseTrash               := cbDeleteToTrash.Checked;
  gRenameSelOnlyName      := cbRenameSelOnlyName.Checked;

  case cbProgressKind.ItemIndex of
    0: gFileOperationsProgressKind := fopkSeparateWindow;
    1: gFileOperationsProgressKind := fopkSeparateWindowMinimized;
    2: gFileOperationsProgressKind := fopkOperationsPanel;
  end;

  gFileOperationsConfirmations := [];
  if cbCopyConfirmation.Checked then
    Include(gFileOperationsConfirmations, focCopy);
  if cbMoveConfirmation.Checked then
    Include(gFileOperationsConfirmations, focMove);
  if cbDeleteConfirmation.Checked then
    Include(gFileOperationsConfirmations, focDelete);
  if cbDeleteToTrashConfirmation.Checked then
    Include(gFileOperationsConfirmations, focDeleteToTrash);
  if cbDeleteReadOnlyConfirmation.Checked then
    Include(gFileOperationsConfirmations, focDeleteReadOnly);
  if cbDeleteHiddenSystemConfirmation.Checked then
    Include(gFileOperationsConfirmations, focDeleteHiddenSystem);
  if cbVerifyChecksumConfirmation.Checked then
    Include(gFileOperationsConfirmations, focVerifyChecksum);
  if cbTestArchiveConfirmation.Checked then
    Include(gFileOperationsConfirmations, focTestArchive);
  gTypeOfDuplicatedRename := tDuplicatedRename(cmbTypeOfDuplicatedRename.ItemIndex);
end;

constructor TfrmOptionsFileOperations.Create(TheOwner: TComponent);
begin
  inherited Create(TheOwner);
  FLoading := False;
end;

end.

