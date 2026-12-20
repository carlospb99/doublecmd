unit fMultiRenameWait;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  ButtonPanel, uOSForms;

type

  { TfrmMultiRenameWait }

  TfrmMultiRenameWait = class(TModalDialog)
    ButtonPanel: TButtonPanel;
    lblMessage: TLabel;
    procedure FormPaint(Sender: TObject);
  private
    { private declarations }
  public
    { public declarations }
  end;

function ShowMultiRenameWaitForm(const AFileName: String; TheOwner: TCustomForm): Boolean;

implementation

uses
  uShowForm, uGlobs, uFluentTheme, uFluentStyle;

function ShowMultiRenameWaitForm(const AFileName: String; TheOwner: TCustomForm): Boolean;
begin
  with TfrmMultiRenameWait.Create(TheOwner) do
  try
    Hint := AFileName;
    Result := (ShowModal = mrOK);
  finally
    Free;
  end;
end;

{$R *.lfm}

{ TfrmMultiRenameWait }

procedure TfrmMultiRenameWait.FormPaint(Sender: TObject);
var
  I: Integer;
begin
  OnPaint := nil;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    lblMessage.ParentFont := False;
    FluentApplyFont(lblMessage.Font, ffrSecondary);
    lblMessage.Font.Color := FluentCurrentPalette.Text;
    for I := 0 to ButtonPanel.ControlCount - 1 do
      if ButtonPanel.Controls[I] is TBitBtn then
      begin
        TBitBtn(ButtonPanel.Controls[I]).ParentFont := False;
        FluentApplyFont(TBitBtn(ButtonPanel.Controls[I]).Font, ffrSecondary);
        TBitBtn(ButtonPanel.Controls[I]).Font.Color := FluentCurrentPalette.Text;
      end;
  end;
  ShowEditorByGlob(Hint);
end;

end.

