{
   Double Commander
   -------------------------------------------------------------------------
   Window to confirm the execution of command line and its parameters

   Copyright (C) 2015  Alexander Koblov (alexx2000@mail.ru)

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

unit fConfirmCommandLine;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ExtCtrls, Buttons, LMessages;

type
  { TTfrmConfirmCommandLine }
  TTfrmConfirmCommandLine = class(TForm)
    btnCancel: TBitBtn;
    btnOK: TBitBtn;
    lbleCommandLine: TLabeledEdit;
    lbleStartPath: TLabeledEdit;
    lbleParameters: TLabeledEdit;
    procedure FormCreate(Sender: TObject);
  private
    procedure ApplyFluentConfirmTheme(AControl: TControl);
    { private declarations }
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  public
    { public declarations }
  end;

var
  TfrmConfirmCommandLine: TTfrmConfirmCommandLine;

function ConfirmCommandLine(var sCommandLine: string; var sParameter:string; var sStartPath:string):boolean;

implementation

{$R *.lfm}

uses
  uLng,uGlobs, uFluentTheme, uFluentStyle;

function ConfirmCommandLine(var sCommandLine: string; var sParameter:string; var sStartPath:string):boolean;
begin
  with TTfrmConfirmCommandLine.Create(Application) do
  try
    Caption:= rsConfirmExecution;
    lbleCommandLine.Text:=sCommandLine;
    lbleParameters.Text:=sParameter;
    lbleStartPath.Text:=sStartPath;

    Result:= (ShowModal = mrOK);
    if Result then
    begin
      sCommandLine:=lbleCommandLine.Text;
      sParameter:=lbleParameters.Text;
      sStartPath:=lbleStartPath.Text;
    end;
  finally
    Free;
  end;
end;

{ TTfrmConfirmCommandLine }
procedure TTfrmConfirmCommandLine.ApplyFluentConfirmTheme(AControl: TControl);
var
ChildIndex: Integer;
begin
if AControl is TLabeledEdit then
begin
TLabeledEdit(AControl).ParentColor := False;
TLabeledEdit(AControl).Color := FluentCurrentPalette.Button;
TLabeledEdit(AControl).ParentFont := False;
FluentApplyFont(TLabeledEdit(AControl).Font, ffrSecondary);
TLabeledEdit(AControl).Font.Color := FluentCurrentPalette.Text;
end
else if AControl is TLabel then
begin
TLabel(AControl).ParentFont := False;
FluentApplyFont(TLabel(AControl).Font, ffrSecondary);
TLabel(AControl).Font.Color := FluentCurrentPalette.Text;
end
else if AControl is TBitBtn then
begin
TBitBtn(AControl).ParentFont := False;
FluentApplyFont(TBitBtn(AControl).Font, ffrSecondary);
TBitBtn(AControl).Font.Color := FluentCurrentPalette.Text;
end;
if AControl is TWinControl then
for ChildIndex := 0 to TWinControl(AControl).ControlCount - 1 do
ApplyFluentConfirmTheme(TWinControl(AControl).Controls[ChildIndex]);
end;

procedure TTfrmConfirmCommandLine.CMThemeChanged(var Message: TLMessage);
begin
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentConfirmTheme(Self);
  end;
end;

procedure TTfrmConfirmCommandLine.FormCreate(Sender: TObject);
begin
  InitPropStorage(Self);
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentConfirmTheme(Self);
  end;
end;



end.

