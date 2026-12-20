{
  Double Commander
  -------------------------------------------------------------------------
  Fluent visual palette

  The values in this unit are taken from the approved HTML mockup:
  doc/maqueta/double-commander-fluent.html.
  Keep this palette independent from the existing color themes so the
  original interface remains unchanged when Fluent style is disabled.
}

unit uFluentTheme;

{$mode objfpc}{$H+}

interface

uses
  Graphics;

type
  TFluentThemeMode = (ftmLight, ftmDark);
  TFluentThemePreference = (ftpSystem, ftpLight, ftpDark);

  TFluentPalette = record
    Background: TColor;
    BackgroundSecondary: TColor;
    Text: TColor;
    Border: TColor;
    SecondaryText: TColor;
    Hover: TColor;
    Button: TColor;
    SideSurface: TColor;
    Selection: TColor;
    Accent: TColor;
    Track: TColor;
    Panel: TColor;
    Header: TColor;
    Focus: TColor;
    TagRedBackground: TColor;
    TagRedText: TColor;
    TagBlueBackground: TColor;
    TagBlueText: TColor;
  end;

function FluentPalette(AMode: TFluentThemeMode): TFluentPalette;
function FluentCurrentThemeMode: TFluentThemeMode;
function FluentThemePreference: TFluentThemePreference;
procedure FluentSetThemePreference(APreference: TFluentThemePreference);
function FluentCurrentPalette: TFluentPalette;

implementation

{$IF DEFINED(LCLWIN32) and DEFINED(DARKWIN)}
uses
  uDarkStyle;
{$ENDIF}

var
  GFluentThemePreference: TFluentThemePreference = ftpSystem;

function FluentThemePreference: TFluentThemePreference;
begin
  Result := GFluentThemePreference;
end;

procedure FluentSetThemePreference(APreference: TFluentThemePreference);
begin
  GFluentThemePreference := APreference;
end;

function FluentCurrentThemeMode: TFluentThemeMode;
begin
  case GFluentThemePreference of
    ftpLight: Exit(ftmLight);
    ftpDark: Exit(ftmDark);
  end;
  {$IF DEFINED(LCLWIN32) and DEFINED(DARKWIN)}
  if g_darkModeEnabled then
    Result := ftmDark
  else
    Result := ftmLight;
  {$ELSE}
  Result := ftmLight;
  {$ENDIF}
end;

function FluentCurrentPalette: TFluentPalette;
begin
  Result := FluentPalette(FluentCurrentThemeMode);
end;

function FluentPalette(AMode: TFluentThemeMode): TFluentPalette;
begin
  if AMode = ftmDark then
  begin
    Result.Background := RGBToColor($20, $21, $27);
    Result.BackgroundSecondary := RGBToColor($20, $21, $27);
    Result.Text := RGBToColor($F2, $F2, $F2);
    Result.Border := RGBToColor($3A, $3D, $47);
    Result.SecondaryText := RGBToColor($B9, $BD, $C8);
    Result.Hover := RGBToColor($35, $38, $41);
    Result.Button := RGBToColor($30, $33, $3C);
    Result.SideSurface := RGBToColor($2B, $2C, $32);
    Result.Selection := RGBToColor($34, $46, $5B);
    Result.Accent := RGBToColor($60, $CD, $FF);
    Result.Track := RGBToColor($45, $4A, $57);
    Result.Panel := RGBToColor($29, $2B, $33);
    Result.Header := RGBToColor($29, $2B, $33);
    Result.Focus := RGBToColor($35, $51, $6B);
    Result.TagRedBackground := RGBToColor($5A, $2A, $2A);
    Result.TagRedText := RGBToColor($FF, $B4, $AB);
    Result.TagBlueBackground := RGBToColor($1F, $3F, $5C);
    Result.TagBlueText := RGBToColor($9E, $D4, $FF);
  end
  else
  begin
    Result.Background := RGBToColor($F1, $F3, $F6);
    Result.BackgroundSecondary := RGBToColor($F1, $F3, $F6);
    Result.Text := RGBToColor($20, $21, $24);
    Result.Border := RGBToColor($E3, $E5, $EA);
    Result.SecondaryText := RGBToColor($5F, $63, $68);
    Result.Hover := RGBToColor($EF, $F2, $F6);
    Result.Button := RGBToColor($F5, $F6, $F8);
    Result.SideSurface := RGBToColor($F8, $F9, $FB);
    Result.Selection := RGBToColor($E5, $F0, $FB);
    Result.Accent := RGBToColor($00, $67, $C0);
    Result.Track := RGBToColor($D5, $D9, $E0);
    Result.Panel := clWhite;
    Result.Header := clWhite;
    Result.Focus := RGBToColor($D7, $E7, $F7);
    Result.TagRedBackground := RGBToColor($FD, $E7, $E7);
    Result.TagRedText := RGBToColor($B4, $23, $18);
    Result.TagBlueBackground := RGBToColor($DD, $EB, $FA);
    Result.TagBlueText := RGBToColor($0B, $5C, $AD);
  end;
end;

end.
