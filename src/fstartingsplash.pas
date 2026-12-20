unit fstartingsplash;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls;

type

  { TfrmStartingSplash }

  TfrmStartingSplash = class(TForm)
    imgLogo: TImage;
    lblBuild: TLabel;
    lblCommit: TLabel;
    lblFreePascalVer: TLabel;
    lblLazarusVer: TLabel;
    lblOperatingSystem: TLabel;
    lblPlatform: TLabel;
    lblRevision: TLabel;
    lblTitle: TLabel;
    lblVersion: TLabel;
    lblWidgetsetVer: TLabel;
    pnlVersionInfos: TPanel;
    pnlInfo: TPanel;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormHide(Sender: TObject);
  private
    procedure ApplyFluentSplashTheme(AControl: TControl);
  public
    procedure AfterConstruction; override;
  end;

var
  frmStartingSplash: TfrmStartingSplash;

implementation

{$R *.lfm}

uses
  dmCommonData, uDCVersion, uGlobs, uFluentTheme, uFluentStyle;

{ TfrmStartingSplash }

procedure TfrmStartingSplash.ApplyFluentSplashTheme(AControl: TControl);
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
  end;

  if AControl = lblTitle then
  begin
    lblTitle.Font.Style := [fsBold];
    lblTitle.Font.Color := FluentCurrentPalette.Accent;
  end;

  if AControl is TWinControl then
    for ChildIndex := 0 to TWinControl(AControl).ControlCount - 1 do
      ApplyFluentSplashTheme(TWinControl(AControl).Controls[ChildIndex]);
end;

procedure TfrmStartingSplash.FormCreate(Sender: TObject);
begin
  lblVersion.Caption         := lblVersion.Caption + #32 + dcVersion;
  lblRevision.Caption        := lblRevision.Caption + #32 + dcRevision;
  lblCommit.Caption          := lblCommit.Caption + #32 + dcCommit;
  lblBuild.Caption           := lblBuild.Caption + #32 + dcBuildDate;
  lblLazarusVer.Caption      := lblLazarusVer.Caption + #32 + dcLazVersion;
  lblFreePascalVer.Caption   := lblFreePascalVer.Caption + #32 + fpcVersion;
  lblPlatform.Caption        := TargetCPU + '-' + TargetOS + '-' + TargetWS;
  lblOperatingSystem.Caption := OSVersion;
  lblWidgetsetVer.Caption    := WSVersion;
  if gFluentStyleEnabled then
  begin
    Color := FluentCurrentPalette.Background;
    ApplyFluentSplashTheme(Self);
  end;
end;

procedure TfrmStartingSplash.FormClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  CloseAction:= caFree;
end;

procedure TfrmStartingSplash.FormHide(Sender: TObject);
begin
  Close();
end;

procedure TfrmStartingSplash.AfterConstruction;
begin
  inherited AfterConstruction;
  TdmComData.LoadLogo(Self, imgLogo);
end;

end.

