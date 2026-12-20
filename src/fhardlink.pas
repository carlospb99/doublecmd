unit fHardLink;

interface

uses
  SysUtils, Classes, Controls, Forms, StdCtrls, Buttons, LMessages;

type

  { TfrmHardLink }

  TfrmHardLink = class(TForm)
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
    procedure ApplyFluentHardLinkTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;

  public
    constructor Create(TheOwner: TComponent;
                       CurrentPath: String); reintroduce;
  end;

function ShowHardLinkForm(TheOwner: TComponent; const sExistingFile, sLinkToCreate, CurrentPath: String): Boolean;

implementation

{$R *.lfm}

uses
  LazFileUtils, uLng, uGlobs, uLog, uShowMsg, DCStrUtils, DCOSUtils, uAdministrator,
  uFluentTheme, uFluentStyle;

function ShowHardLinkForm(TheOwner: TComponent; const sExistingFile, sLinkToCreate, CurrentPath: String): Boolean;
begin
  with TfrmHardLink.Create(TheOwner, CurrentPath) do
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

procedure TfrmHardLink.ApplyFluentHardLinkTheme(AControl: TControl);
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
    else if AControl is TBitBtn then
    begin
      TBitBtn(AControl).ParentFont:= False;
      FluentApplyFont(TBitBtn(AControl).Font, ffrSecondary);
      TBitBtn(AControl).Font.Color:= FluentCurrentPalette.Text;
    end;
    if AControl is TWinControl then
      for I:= 0 to TWinControl(AControl).ControlCount - 1 do
        ApplyFluentHardLinkTheme(TWinControl(AControl).Controls[I]);
  end;

constructor TfrmHardLink.Create(TheOwner: TComponent;
                                CurrentPath: String);
begin
  inherited Create(TheOwner);
  FCurrentPath := CurrentPath;
  if gFluentStyleEnabled then
  begin
    ParentColor:= False;
    Color:= FluentCurrentPalette.Background;
    ApplyFluentHardLinkTheme(Self);
  end;
end;

procedure TfrmHardLink.CMThemeChanged(var Message: TLMessage);
begin
  inherited;
  if gFluentStyleEnabled then
  begin
    ParentColor:= False;
    Color:= FluentCurrentPalette.Background;
    ApplyFluentHardLinkTheme(Self);
  end;
end;

procedure TfrmHardLink.btnOKClick(Sender: TObject);
var
  sSrc, sDst, Message: String;
  AElevate: TDuplicates = dupIgnore;
begin
  sSrc:=edtExistingFile.Text;
  sDst:=edtLinkToCreate.Text;

  if CompareFilenames(sSrc, sDst) = 0 then Exit;

  sSrc := GetAbsoluteFileName(FCurrentPath, sSrc);
  sDst := GetAbsoluteFileName(FCurrentPath, sDst);

  PushPop(AElevate);
  try
    if CreateHardLinkUAC(sSrc, sDst) then
      begin
        // write log
        if (log_cp_mv_ln in gLogOptions) and (log_success in gLogOptions) then
          logWrite(Format(rsMsgLogSuccess+rsMsgLogLink,[sSrc+' -> '+sDst]), lmtSuccess);
      end
    else
      begin
        Message:= mbSysErrorMessage;
        // write log
        if (log_cp_mv_ln in gLogOptions) and (log_errors in gLogOptions) then
          logWrite(Format(rsMsgLogError+rsMsgLogLink,[sSrc+' -> '+sDst]), lmtError);
        // Standart error modal dialog
        MsgError(rsHardErrCreate + LineEnding + LineEnding + Message);
      end;
  finally
    PushPop(AElevate);
  end;
end;

procedure TfrmHardLink.FormShow(Sender: TObject);
begin
  edtLinkToCreate.SelectAll;
end;

end.
