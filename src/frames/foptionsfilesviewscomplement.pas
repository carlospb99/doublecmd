{
   Double Commander
   -------------------------------------------------------------------------
   Files views complement options page

   Copyright (C) 2018-2022 Alexander Koblov (alexx2000@mail.ru)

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

unit fOptionsFilesViewsComplement;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StdCtrls, Graphics, ExtCtrls, Spin,
  KASButtonPanel, fOptionsFrame;

type

  { TfrmOptionsFilesViewsComplement }

  TfrmOptionsFilesViewsComplement = class(TOptionsEditor)
    btnAddAttribute: TButton;
    btnAttrsHelp: TButton;
    cbDblClickToParent: TCheckBox;
    cbHighlightUpdatedFiles: TCheckBox;
    cbDirBrackets: TCheckBox;
    cbListFilesInThread: TCheckBox;
    cbLoadIconsSeparately: TCheckBox;
    cbDelayLoadingTabs: TCheckBox;
    cbShowSystemFiles: TCheckBox;
    cbSpaceMovesDown: TCheckBox;
    cbInplaceRename: TCheckBox;
    gbMisc: TGroupBox;
    lblExtraLineSpan: TLabel;
    pnlDefaultAttribute: TKASButtonPanel;
    chkMarkMaskFilterWindows: TCheckBox;
    gbMarking: TGroupBox;
    lbAttributeMask: TLabel;
    edtDefaultAttribute: TEdit;
    chkMarkMaskShowAttribute: TCheckBox;
    speExtraLineSpan: TSpinEdit;
    procedure btnAddAttributeClick(Sender: TObject);
    procedure btnAttrsHelpClick(Sender: TObject);
  private
    procedure OnAddAttribute(Sender: TObject);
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
  HelpIntfs, fAttributesEdit, uGlobs, uLng;

{ TfrmOptionsFilesViewsComplement }

procedure TfrmOptionsFilesViewsComplement.Init;
begin
  Font.Name := 'Segoe UI';
  Font.Height := -13;
  cbDblClickToParent.Font.Name := 'Segoe UI';
  cbHighlightUpdatedFiles.Font.Name := 'Segoe UI';
  cbDirBrackets.Font.Name := 'Segoe UI';
  cbListFilesInThread.Font.Name := 'Segoe UI';
  cbLoadIconsSeparately.Font.Name := 'Segoe UI';
  cbDelayLoadingTabs.Font.Name := 'Segoe UI';
  cbShowSystemFiles.Font.Name := 'Segoe UI';
  cbSpaceMovesDown.Font.Name := 'Segoe UI';
  cbInplaceRename.Font.Name := 'Segoe UI';
  gbMisc.Font.Name := 'Segoe UI';
  gbMarking.Font.Name := 'Segoe UI';
  lblExtraLineSpan.Font.Name := 'Segoe UI';
  lbAttributeMask.Font.Name := 'Segoe UI';
  edtDefaultAttribute.Font.Name := 'Segoe UI';
  if Assigned(gColors.FilePanel) then
  begin
    Color := gColors.FilePanel^.BackColor;
    Font.Color := gColors.FilePanel^.ForeColor;
    gbMisc.Font.Color := gColors.FilePanel^.ForeColor;
    gbMarking.Font.Color := gColors.FilePanel^.ForeColor;
    lblExtraLineSpan.Font.Color := gColors.FilePanel^.ForeColor;
    lbAttributeMask.Font.Color := gColors.FilePanel^.ForeColor;
    edtDefaultAttribute.Color := gColors.FilePanel^.BackColor;
    edtDefaultAttribute.Font.Color := gColors.FilePanel^.ForeColor;
  end;
end;

procedure TfrmOptionsFilesViewsComplement.Load;
begin
  cbSpaceMovesDown.Checked := gSpaceMovesDown;
  cbDirBrackets.Checked := gDirBrackets;
  cbShowSystemFiles.Checked:= gShowSystemFiles;
  {$IFDEF LCLCARBON}
  // Under Mac OS X loading file list in separate thread are very very slow
  // so disable and hide this option under Mac OS X Carbon
  cbListFilesInThread.Visible:= False;
  {$ELSE}
  cbListFilesInThread.Checked:= gListFilesInThread;
  {$ENDIF}
  cbLoadIconsSeparately.Checked:= gLoadIconsSeparately;
  cbDelayLoadingTabs.Checked:= gDelayLoadingTabs;
  cbHighlightUpdatedFiles.Checked:= gHighlightUpdatedFiles;
  cbInplaceRename.Checked := gInplaceRename;
  cbDblClickToParent.Checked := gDblClickToParent;

  chkMarkMaskFilterWindows.Checked := gMarkMaskFilterWindows;
  chkMarkMaskShowAttribute.Checked := gMarkShowWantedAttribute;
  edtDefaultAttribute.Text := gMarkDefaultWantedAttribute;

  speExtraLineSpan.Value:= gExtraLineSpan;
end;

function TfrmOptionsFilesViewsComplement.Save: TOptionsEditorSaveFlags;
begin
  gSpaceMovesDown := cbSpaceMovesDown.Checked;
  gDirBrackets := cbDirBrackets.Checked;
  gShowSystemFiles:= cbShowSystemFiles.Checked;
  gListFilesInThread:= cbListFilesInThread.Checked;
  gLoadIconsSeparately:= cbLoadIconsSeparately.Checked;
  gDelayLoadingTabs := cbDelayLoadingTabs.Checked;
  gHighlightUpdatedFiles := cbHighlightUpdatedFiles.Checked;
  gInplaceRename := cbInplaceRename.Checked;
  gDblClickToParent := cbDblClickToParent.Checked;

  gMarkMaskFilterWindows := chkMarkMaskFilterWindows.Checked;
  gMarkShowWantedAttribute := chkMarkMaskShowAttribute.Checked;
  gMarkDefaultWantedAttribute := edtDefaultAttribute.Text;

  gExtraLineSpan:= speExtraLineSpan.Value;

  Result := [];
end;

class function TfrmOptionsFilesViewsComplement.GetIconIndex: Integer;
begin
  Result := 29;
end;

class function TfrmOptionsFilesViewsComplement.GetTitle: String;
begin
  Result := rsOptionsEditorFilesViewsComplement;
end;


procedure TfrmOptionsFilesViewsComplement.btnAddAttributeClick(Sender: TObject);
var
  FFrmAttributesEdit: TfrmAttributesEdit;
begin
  FFrmAttributesEdit := TfrmAttributesEdit.Create(Owner);
  try
  FFrmAttributesEdit.OnOk := @OnAddAttribute;
  FFrmAttributesEdit.Reset;
  FFrmAttributesEdit.ShowModal;
  finally
    FFrmAttributesEdit.Free;
  end;
end;

procedure TfrmOptionsFilesViewsComplement.btnAttrsHelpClick(Sender: TObject);
begin
  ShowHelpOrErrorForKeyword('', edtDefaultAttribute.HelpKeyword);
end;

procedure TfrmOptionsFilesViewsComplement.OnAddAttribute(Sender: TObject);
var
  sAttr: String;
begin
  sAttr := edtDefaultAttribute.Text;
  if edtDefaultAttribute.SelStart > 0 then
    Insert((Sender as TfrmAttributesEdit).AttrsAsText, sAttr, edtDefaultAttribute.SelStart + 1) // Insert at caret position.
  else
    sAttr := sAttr + (Sender as TfrmAttributesEdit).AttrsAsText;
  edtDefaultAttribute.Text := sAttr;
end;

end.

