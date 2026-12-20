unit fhotdirexportimport;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, StdCtrls,
  Buttons, ComCtrls, LMessages;

type

  { Tfrmhotdirexportimport }

  Tfrmhotdirexportimport = class(TForm)
    btnSelectAll: TBitBtn;
    btnSelectionDone: TBitBtn;
    btnCancelImportation: TBitBtn;
    lblHintHoldControl: TLabel;
    lbHint: TLabel;
    tvDirectoryHotlistToExportImport: TTreeView;
    procedure FormCreate(Sender: TObject);
  private
    { private declarations }
    procedure ApplyFluentHotlistTheme(AControl: TControl);
  protected
    procedure CMThemeChanged(var Message: TLMessage); message CM_THEMECHANGED;
  public
    { public declarations }
  end;

var
  frmhotdirexportimport: Tfrmhotdirexportimport;

implementation

{$R *.lfm}

uses
  uGlobs, uFluentTheme, uFluentStyle;

{ Tfrmhotdirexportimport }

procedure Tfrmhotdirexportimport.ApplyFluentHotlistTheme(AControl: TControl);
  var
    ChildIndex: Integer;
  begin
    if AControl is TTreeView then
    begin
      TTreeView(AControl).ParentColor := False;
      TTreeView(AControl).Color := FluentCurrentPalette.BackgroundSecondary;
      TTreeView(AControl).ParentFont := False;
      FluentApplyFont(TTreeView(AControl).Font, ffrSecondary);
      TTreeView(AControl).Font.Color := FluentCurrentPalette.Text;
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
        ApplyFluentHotlistTheme(TWinControl(AControl).Controls[ChildIndex]);
  end;

procedure Tfrmhotdirexportimport.FormCreate(Sender: TObject);
begin
  InitPropStorage(Self);
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentHotlistTheme(Self);
  end;
end;

procedure Tfrmhotdirexportimport.CMThemeChanged(var Message: TLMessage);
begin
  inherited;
  if gFluentStyleEnabled then
  begin
    ParentColor := False;
    Color := FluentCurrentPalette.Background;
    ApplyFluentHotlistTheme(Self);
  end;
end;

end.

