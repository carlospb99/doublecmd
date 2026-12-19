{
   Double Commander
   -------------------------------------------------------------------------
   Columns files view options page

   Copyright (C) 2006-2011  Koblov Alexander (Alexx2000@mail.ru)

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 2 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program; if not, write to the Free Software
   Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
}

unit fOptionsColumnsView;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  fOptionsFrame, StdCtrls;

type

  { TfrmOptionsColumnsView }

  TfrmOptionsColumnsView = class(TOptionsEditor)
    cbCutTextToColWidth: TCheckBox;
    cbExtendCellWidth: TCheckBox;
    cbGridHorzLine: TCheckBox;
    cbGridVertLine: TCheckBox;
    cbColumnsTitleLikeValues: TCheckBox;
    chkAutoFillColumns: TCheckBox;
    cmbAutoSizeColumn: TComboBox;
    gbShowGrid: TGroupBox;
    grpMisc: TGroupBox;
    grpAutosizeColumns: TGroupBox;
    lblAutoSizeColumn: TLabel;
    procedure cbExtendCellWidthChange(Sender: TObject);
    procedure cbGridVertLineChange(Sender: TObject);
  protected
    procedure Init; override;
    procedure Load; override;
    function Save: TOptionsEditorSaveFlags; override;
  public
    class function GetIconIndex: Integer; override;
    class function GetTitle: String; override;
  end;

implementation

{$R *.lfm}

uses
  DCStrUtils, uGlobs, uLng;

{ TfrmOptionsColumnsView }

procedure TfrmOptionsColumnsView.cbExtendCellWidthChange(Sender: TObject);
begin
  if cbExtendCellWidth.Checked then cbGridVertLine.Checked:= False;
end;

procedure TfrmOptionsColumnsView.cbGridVertLineChange(Sender: TObject);
begin
  if cbGridVertLine.Checked then cbExtendCellWidth.Checked:= False;
end;

procedure TfrmOptionsColumnsView.Init;
begin
  Font.Name := 'Segoe UI';
  Font.Height := -13;
  grpAutosizeColumns.Font.Name := 'Segoe UI';
  gbShowGrid.Font.Name := 'Segoe UI';
  grpMisc.Font.Name := 'Segoe UI';
  cbCutTextToColWidth.Font.Name := 'Segoe UI';
  cbExtendCellWidth.Font.Name := 'Segoe UI';
  cbGridHorzLine.Font.Name := 'Segoe UI';
  cbGridVertLine.Font.Name := 'Segoe UI';
  cbColumnsTitleLikeValues.Font.Name := 'Segoe UI';
  chkAutoFillColumns.Font.Name := 'Segoe UI';
  lblAutoSizeColumn.Font.Name := 'Segoe UI';
  cmbAutoSizeColumn.Font.Name := 'Segoe UI';
  if Assigned(gColors.FilePanel) then
  begin
    Color := gColors.FilePanel^.BackColor;
    Font.Color := gColors.FilePanel^.ForeColor;
    grpAutosizeColumns.Color := gColors.FilePanel^.BackColor;
    grpAutosizeColumns.Font.Color := gColors.FilePanel^.ForeColor;
    gbShowGrid.Color := gColors.FilePanel^.BackColor;
    gbShowGrid.Font.Color := gColors.FilePanel^.ForeColor;
    grpMisc.Color := gColors.FilePanel^.BackColor;
    grpMisc.Font.Color := gColors.FilePanel^.ForeColor;
    cmbAutoSizeColumn.Color := gColors.FilePanel^.BackColor;
    cmbAutoSizeColumn.Font.Color := gColors.FilePanel^.ForeColor;
    cbCutTextToColWidth.Font.Color := gColors.FilePanel^.ForeColor;
    cbExtendCellWidth.Font.Color := gColors.FilePanel^.ForeColor;
    cbGridHorzLine.Font.Color := gColors.FilePanel^.ForeColor;
    cbGridVertLine.Font.Color := gColors.FilePanel^.ForeColor;
    cbColumnsTitleLikeValues.Font.Color := gColors.FilePanel^.ForeColor;
    chkAutoFillColumns.Font.Color := gColors.FilePanel^.ForeColor;
    lblAutoSizeColumn.Font.Color := gColors.FilePanel^.ForeColor;
  end;
  ParseLineToList(rsOptAutoSizeColumn, cmbAutoSizeColumn.Items);
end;

procedure TfrmOptionsColumnsView.Load;
begin
  cbGridVertLine.Checked      := gGridVertLine;
  cbGridHorzLine.Checked      := gGridHorzLine;

  chkAutoFillColumns.Checked  := gAutoFillColumns;
  cmbAutoSizeColumn.ItemIndex := gAutoSizeColumn;

  cbColumnsTitleLikeValues.Checked := gColumnsTitleLikeValues;
  cbCutTextToColWidth.Checked := gCutTextToColWidth;
  cbExtendCellWidth.Checked   := gExtendCellWidth;
end;

function TfrmOptionsColumnsView.Save: TOptionsEditorSaveFlags;
begin
  gGridVertLine      := cbGridVertLine.Checked;
  gGridHorzLine      := cbGridHorzLine.Checked;

  gAutoFillColumns   := chkAutoFillColumns.Checked;
  gAutoSizeColumn    := cmbAutoSizeColumn.ItemIndex;

  gColumnsTitleLikeValues := cbColumnsTitleLikeValues.Checked;
  gCutTextToColWidth := cbCutTextToColWidth.Checked;
  gExtendCellWidth   := cbExtendCellWidth.Checked;

  Result := [];
end;

class function TfrmOptionsColumnsView.GetIconIndex: Integer;
begin
  Result := 13;
end;

class function TfrmOptionsColumnsView.GetTitle: String;
begin
  Result := rsOptionsEditorColumnsView;
end;

end.

