{
   Double Commander
   -------------------------------------------------------------------------
   Mouse options page

   Copyright (C) 2006-2018 Alexander Koblov (alexx2000@mail.ru)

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

unit fOptionsMouse;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  fOptionsFrame, StdCtrls, Spin, ExtCtrls;

type

  { TfrmOptionsMouse }

  TfrmOptionsMouse = class(TOptionsEditor)
    cbMouseMode: TComboBox;
    cbSelectionByMouse: TCheckBox;
    chkCursorNoFollow: TCheckBox;
    chkZoomWithCtrlWheel: TCheckBox;
    chkMouseSelectionIconClick: TCheckBox;
    gbZoom: TGroupBox;
    gbScrolling: TGroupBox;
    gbSelection: TGroupBox;
    gbOpenWith: TGroupBox;
    lblMouseMode: TLabel;
    rbDoubleClick: TRadioButton;
    rbSingleClickBoth: TRadioButton;
    rbSingleClickFolders: TRadioButton;
    rbScrollLineByLine: TRadioButton;
    rbScrollLineByLineCursor: TRadioButton;
    rbScrollPageByPage: TRadioButton;
    seWheelScrollLines: TSpinEdit;
    procedure cbSelectionByMouseChange(Sender: TObject);
    procedure rbDoubleClickChange(Sender: TObject);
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

{ TfrmOptionsMouse }

procedure TfrmOptionsMouse.cbSelectionByMouseChange(Sender: TObject);
begin
  cbMouseMode.Enabled:= cbSelectionByMouse.Checked;
  chkMouseSelectionIconClick.Enabled:= cbSelectionByMouse.Checked;
  if not cbSelectionByMouse.Checked then chkMouseSelectionIconClick.Checked:= False;
end;

procedure TfrmOptionsMouse.rbDoubleClickChange(Sender: TObject);
begin
  chkCursorNoFollow.Enabled:= not rbDoubleClick.Checked;
  if rbDoubleClick.Checked then chkCursorNoFollow.Checked:= False;
end;

procedure TfrmOptionsMouse.Init;
begin
  Font.Name := 'Segoe UI';
  Font.Height := -13;
  gbSelection.Font.Name := 'Segoe UI';
  gbScrolling.Font.Name := 'Segoe UI';
  gbZoom.Font.Name := 'Segoe UI';
  gbOpenWith.Font.Name := 'Segoe UI';
  cbMouseMode.Font.Name := 'Segoe UI';
  cbSelectionByMouse.Font.Name := 'Segoe UI';
  chkCursorNoFollow.Font.Name := 'Segoe UI';
  chkZoomWithCtrlWheel.Font.Name := 'Segoe UI';
  chkMouseSelectionIconClick.Font.Name := 'Segoe UI';
  lblMouseMode.Font.Name := 'Segoe UI';
  rbDoubleClick.Font.Name := 'Segoe UI';
  rbSingleClickBoth.Font.Name := 'Segoe UI';
  rbSingleClickFolders.Font.Name := 'Segoe UI';
  rbScrollLineByLine.Font.Name := 'Segoe UI';
  rbScrollLineByLineCursor.Font.Name := 'Segoe UI';
  rbScrollPageByPage.Font.Name := 'Segoe UI';
  seWheelScrollLines.Font.Name := 'Segoe UI';
  if Assigned(gColors.FilePanel) then
  begin
    Color := gColors.FilePanel^.BackColor;
    Font.Color := gColors.FilePanel^.ForeColor;
    gbSelection.Color := gColors.FilePanel^.BackColor;
    gbSelection.Font.Color := gColors.FilePanel^.ForeColor;
    gbScrolling.Color := gColors.FilePanel^.BackColor;
    gbScrolling.Font.Color := gColors.FilePanel^.ForeColor;
    gbZoom.Color := gColors.FilePanel^.BackColor;
    gbZoom.Font.Color := gColors.FilePanel^.ForeColor;
    gbOpenWith.Color := gColors.FilePanel^.BackColor;
    gbOpenWith.Font.Color := gColors.FilePanel^.ForeColor;
    cbMouseMode.Color := gColors.FilePanel^.BackColor;
    cbMouseMode.Font.Color := gColors.FilePanel^.ForeColor;
    seWheelScrollLines.Color := gColors.FilePanel^.BackColor;
    seWheelScrollLines.Font.Color := gColors.FilePanel^.ForeColor;
    cbSelectionByMouse.Font.Color := gColors.FilePanel^.ForeColor;
    chkCursorNoFollow.Font.Color := gColors.FilePanel^.ForeColor;
    chkZoomWithCtrlWheel.Font.Color := gColors.FilePanel^.ForeColor;
    chkMouseSelectionIconClick.Font.Color := gColors.FilePanel^.ForeColor;
    lblMouseMode.Font.Color := gColors.FilePanel^.ForeColor;
    rbDoubleClick.Font.Color := gColors.FilePanel^.ForeColor;
    rbSingleClickBoth.Font.Color := gColors.FilePanel^.ForeColor;
    rbSingleClickFolders.Font.Color := gColors.FilePanel^.ForeColor;
    rbScrollLineByLine.Font.Color := gColors.FilePanel^.ForeColor;
    rbScrollLineByLineCursor.Font.Color := gColors.FilePanel^.ForeColor;
    rbScrollPageByPage.Font.Color := gColors.FilePanel^.ForeColor;
  end;
  ParseLineToList(rsOptMouseSelectionButton, cbMouseMode.Items);
end;

procedure TfrmOptionsMouse.Load;
begin
  cbSelectionByMouse.Checked:=gMouseSelectionEnabled;
  cbMouseMode.ItemIndex := gMouseSelectionButton;
  seWheelScrollLines.Value:= gWheelScrollLines;
  chkMouseSelectionIconClick.Checked:= Boolean(gMouseSelectionIconClick);

  case gScrollMode of
    smLineByLineCursor:
      rbScrollLineByLineCursor.Checked:= True;
    smLineByLine:
      rbScrollLineByLine.Checked:= True;
    smPageByPage:
      rbScrollPageByPage.Checked:= True;
    else
      rbScrollLineByLine.Checked:= True;
  end;

  chkZoomWithCtrlWheel.Checked:= gZoomWithCtrlWheel;

  case gMouseSingleClickStart of
    0: rbDoubleClick.Checked:= True;
    1, 5: rbSingleClickBoth.Checked:= True;
    2, 6: rbSingleClickFolders.Checked:= True;
  end;
  chkCursorNoFollow.Enabled:= gMouseSingleClickStart > 0;
  chkCursorNoFollow.Checked:= gMouseSingleClickStart > 4;

  cbSelectionByMouseChange(cbSelectionByMouse);
end;

function TfrmOptionsMouse.Save: TOptionsEditorSaveFlags;
begin
  gMouseSelectionEnabled := cbSelectionByMouse.Checked;
  gMouseSelectionButton := cbMouseMode.ItemIndex;
  gWheelScrollLines:= seWheelScrollLines.Value;
  gMouseSelectionIconClick:= Integer(chkMouseSelectionIconClick.Checked);

  if rbScrollLineByLineCursor.Checked then
    gScrollMode:= smLineByLineCursor
  else if rbScrollLineByLine.Checked then
    gScrollMode:= smLineByLine
  else if rbScrollPageByPage.Checked then
    gScrollMode:= smPageByPage;

  gZoomWithCtrlWheel:= chkZoomWithCtrlWheel.Checked;

  if rbDoubleClick.Checked then
    gMouseSingleClickStart:= 0
  else if rbSingleClickBoth.Checked then
    gMouseSingleClickStart:= 1
  else if rbSingleClickFolders.Checked then
    gMouseSingleClickStart:= 2;

  if chkCursorNoFollow.Checked then
    gMouseSingleClickStart += 4;

  Result := [];
end;

class function TfrmOptionsMouse.GetIconIndex: Integer;
begin
  Result := 27;
end;

class function TfrmOptionsMouse.GetTitle: String;
begin
  Result := rsOptionsEditorMouse;
end;

end.

