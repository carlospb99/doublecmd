{
   Double Commander
   -------------------------------------------------------------------------
   Terminal options page

   Copyright (C) 2006-2016 Alexander Koblov (alexx2000@mail.ru)

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 2 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License along
   with this program; if not, write to the Free Software Foundation, Inc.,
   51 Franklin Street, Fifth Floor, Boston, MA 02110-1301 USA.
}

unit fOptionsTerminal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  fOptionsFrame, StdCtrls, ExtCtrls, Buttons, Menus, KASControls;

type

  { TfrmOptionsTerminal }

  TfrmOptionsTerminal = class(TOptionsEditor)
    gbRunInTerminalStayOpen: TKASGroupBox;
    lbRunInTermStayOpenCmd: TLabel;
    edRunInTermStayOpenCmd: TEdit;
    lbRunInTermStayOpenParams: TLabel;
    edRunInTermStayOpenParams: TEdit;
    gbRunInTerminalClose: TKASGroupBox;
    lbRunInTermCloseCmd: TLabel;
    edRunInTermCloseCmd: TEdit;
    lbRunInTermCloseParams: TLabel;
    edRunInTermCloseParams: TEdit;
    gbJustRunTerminal: TKASGroupBox;
    lbRunTermCmd: TLabel;
    edRunTermCmd: TEdit;
    lbRunTermParams: TLabel;
    edRunTermParams: TEdit;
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
  uGlobs, uLng, uDCUtils, uColors;

{ TfrmOptionsTerminal }

procedure TfrmOptionsTerminal.Init;
begin
  Font.Name := 'Segoe UI';
  Font.Height := -13;
  gbRunInTerminalStayOpen.Font.Name := 'Segoe UI';
  gbRunInTerminalClose.Font.Name := 'Segoe UI';
  gbJustRunTerminal.Font.Name := 'Segoe UI';
  lbRunInTermStayOpenCmd.Font.Name := 'Segoe UI';
  lbRunInTermStayOpenParams.Font.Name := 'Segoe UI';
  lbRunInTermCloseCmd.Font.Name := 'Segoe UI';
  lbRunInTermCloseParams.Font.Name := 'Segoe UI';
  lbRunTermCmd.Font.Name := 'Segoe UI';
  lbRunTermParams.Font.Name := 'Segoe UI';
  edRunInTermStayOpenCmd.Font.Name := 'Segoe UI';
  edRunInTermStayOpenParams.Font.Name := 'Segoe UI';
  edRunInTermCloseCmd.Font.Name := 'Segoe UI';
  edRunInTermCloseParams.Font.Name := 'Segoe UI';
  edRunTermCmd.Font.Name := 'Segoe UI';
  edRunTermParams.Font.Name := 'Segoe UI';
  if Assigned(gColors.FilePanel) then
  begin
    Color := gColors.FilePanel^.BackColor;
    Font.Color := gColors.FilePanel^.ForeColor;
    gbRunInTerminalStayOpen.Color := gColors.FilePanel^.BackColor;
    gbRunInTerminalClose.Color := gColors.FilePanel^.BackColor;
    gbJustRunTerminal.Color := gColors.FilePanel^.BackColor;
    gbRunInTerminalStayOpen.Font.Color := gColors.FilePanel^.ForeColor;
    gbRunInTerminalClose.Font.Color := gColors.FilePanel^.ForeColor;
    gbJustRunTerminal.Font.Color := gColors.FilePanel^.ForeColor;
    lbRunInTermStayOpenCmd.Font.Color := gColors.FilePanel^.ForeColor;
    lbRunInTermStayOpenParams.Font.Color := gColors.FilePanel^.ForeColor;
    lbRunInTermCloseCmd.Font.Color := gColors.FilePanel^.ForeColor;
    lbRunInTermCloseParams.Font.Color := gColors.FilePanel^.ForeColor;
    lbRunTermCmd.Font.Color := gColors.FilePanel^.ForeColor;
    lbRunTermParams.Font.Color := gColors.FilePanel^.ForeColor;
    edRunInTermStayOpenCmd.Color := gColors.FilePanel^.BackColor;
    edRunInTermStayOpenParams.Color := gColors.FilePanel^.BackColor;
    edRunInTermCloseCmd.Color := gColors.FilePanel^.BackColor;
    edRunInTermCloseParams.Color := gColors.FilePanel^.BackColor;
    edRunTermCmd.Color := gColors.FilePanel^.BackColor;
    edRunTermParams.Color := gColors.FilePanel^.BackColor;
    edRunInTermStayOpenCmd.Font.Color := gColors.FilePanel^.ForeColor;
    edRunInTermStayOpenParams.Font.Color := gColors.FilePanel^.ForeColor;
    edRunInTermCloseCmd.Font.Color := gColors.FilePanel^.ForeColor;
    edRunInTermCloseParams.Font.Color := gColors.FilePanel^.ForeColor;
    edRunTermCmd.Font.Color := gColors.FilePanel^.ForeColor;
    edRunTermParams.Font.Color := gColors.FilePanel^.ForeColor;
  end;
end;

procedure TfrmOptionsTerminal.Load;
begin
  edRunInTermStayOpenCmd.Text := gRunInTermStayOpenCmd;
  edRunInTermStayOpenParams.Text := gRunInTermStayOpenParams;
  edRunInTermCloseCmd.Text := gRunInTermCloseCmd;
  edRunInTermCloseParams.Text := gRunInTermCloseParams;
  edRunTermCmd.Text := gRunTermCmd;
  edRunTermParams.Text := gRunTermParams;
end;

function TfrmOptionsTerminal.Save: TOptionsEditorSaveFlags;
begin
  gRunInTermStayOpenCmd := edRunInTermStayOpenCmd.Text;
  gRunInTermStayOpenParams := edRunInTermStayOpenParams.Text;
  gRunInTermCloseCmd := edRunInTermCloseCmd.Text;
  gRunInTermCloseParams := edRunInTermCloseParams.Text;
  gRunTermCmd := edRunTermCmd.Text;
  gRunTermParams := edRunTermParams.Text;
  Result := [];
end;

class function TfrmOptionsTerminal.GetIconIndex: Integer;
begin
  Result := 24;
end;

class function TfrmOptionsTerminal.GetTitle: String;
begin
  Result := rsOptionsEditorTerminal;
end;

end.

