unit fSymLink;

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, Buttons;

type

  { TfrmSymLink }

  TfrmSymLink = class(TForm)
    chkUseRelativePath: TCheckBox;
    lblExistingFile: TLabel;
    lblLinkToCreate: TLabel;
    edtExistingFile: TEdit;
    edtLinkToCreate: TEdit;
    btnOK: TBitBtn;
    btnCancel: TBitBtn;
    procedure btnOKClick(Sender: TObject);
    procedure FormShow(Sender: TObject);

  private
    FCurrentPath: String;

  public
    constructor Create(TheOwner: TComponent;
                       CurrentPath: String); reintroduce;
  end;

function ShowSymLinkForm(TheOwner: TComponent; const sExistingFile, sLinkToCreate, CurrentPath: String): Boolean;

implementation

{$R *.lfm}

uses
  LazFileUtils, uLng, uGlobs, uLog, uShowMsg, DCStrUtils, DCOSUtils, uAdministrator,
  uFluentTheme, uFluentStyle;

function ShowSymLinkForm(TheOwner: TComponent; const sExistingFile, sLinkToCreate, CurrentPath: String): Boolean;
begin
  with TfrmSymLink.Create(TheOwner, CurrentPath) do
  begin
    try
      edtLinkToCreate.Text := sLinkToCreate;
      edtExistingFile.Text := sExistingFile;
      Result:= (ShowModal = mrOK);
    finally
      Free;
    end;
  end;
end;

constructor TfrmSymLink.Create(TheOwner: TComponent;
                               CurrentPath: String);
  procedure ApplyFluentSymLinkTheme(AControl: TControl);
  var
    I: Integer;
  begin
    if AControl is TLabel then
    begin
      TLabel(AControl).ParentFont:= False;
      FluentApplyFont(TLabel(AControl).Font, ffrSecondary);
      TLabel(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TEdit then
    begin
      TEdit(AControl).ParentColor:= False;
      TEdit(AControl).Color:= FluentCurrentPalette.Button;
      TEdit(AControl).ParentFont:= False;
      FluentApplyFont(TEdit(AControl).Font, ffrSecondary);
      TEdit(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TCheckBox then
    begin
      TCheckBox(AControl).ParentFont:= False;
      FluentApplyFont(TCheckBox(AControl).Font, ffrSecondary);
      TCheckBox(AControl).Font.Color:= FluentCurrentPalette.Text;
    end
    else if AControl is TBitBtn then
    begin
      TBitBtn(AControl).ParentFont:= False;
      FluentApplyFont(TBitBtn(AControl).Font, ffrSecondary);
      TBitBtn(AControl).Font.Color:= FluentCurrentPalette.Text;
    end;
    if AControl is TWinControl then
      for I:= 0 to TWinControl(AControl).ControlCount - 1 do
        ApplyFluentSymLinkTheme(TWinControl(AControl).Controls[I]);
  end;
begin
  inherited Create(TheOwner);
  FCurrentPath := CurrentPath;
  if gFluentStyleEnabled then
  begin
    ParentColor:= False;
    Color:= FluentCurrentPalette.Background;
    ApplyFluentSymLinkTheme(Self);
  end;
end;

procedure TfrmSymLink.btnOKClick(Sender: TObject);
var
  sSrc, sDst, Message: String;
  AElevate: TDuplicates = dupIgnore;
begin
  sSrc:=edtExistingFile.Text;
  sDst:=edtLinkToCreate.Text;

  if CompareFilenames(sSrc, sDst) = 0 then Exit;

  sDst := GetAbsoluteFileName(FCurrentPath, sDst);

  if chkUseRelativePath.Checked then begin
    sSrc:= CreateRelativePath(sSrc, ExtractFileDir(sDst));
  end;

  PushPop(AElevate);
  try
    if CreateSymbolicLinkUAC(sSrc, sDst) then
      begin
        // write log
        if (log_cp_mv_ln in gLogOptions) and (log_success in gLogOptions) then
          logWrite(Format(rsMsgLogSuccess+rsMsgLogSymLink,[sSrc+' -> '+sDst]), lmtSuccess);
      end
    else
      begin
        Message:= mbSysErrorMessage;
        // write log
        if (log_cp_mv_ln in gLogOptions) and (log_errors in gLogOptions) then
          logWrite(Format(rsMsgLogError+rsMsgLogSymLink,[sSrc+' -> '+sDst]), lmtError);
        // Standart error modal dialog
        MsgError(rsSymErrCreate + LineEnding + LineEnding + Message);
      end;
  finally
    PushPop(AElevate);
  end;
end;

procedure TfrmSymLink.FormShow(Sender: TObject);
begin
  edtLinkToCreate.SelectAll;
end;

end.
