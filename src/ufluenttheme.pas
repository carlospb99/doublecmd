unit uFluentTheme;

{$mode objfpc}{$H+}

interface

uses
  Graphics;

type
  TFluentThemeMode = (ftmLight, ftmDark);

  TFluentPalette = record
    WindowBackground: TColor;
    PanelBackground: TColor;
    HeaderBackground: TColor;
    FieldBackground: TColor;
    Border: TColor;
    Text: TColor;
    SecondaryText: TColor;
    Accent: TColor;
    Selection: TColor;
    Focus: TColor;
    Hover: TColor;
    Track: TColor;
    TagRedText: TColor;
    TagRedBackground: TColor;
    TagBlueText: TColor;
    TagBlueBackground: TColor;
  end;

function FluentPalette(AMode: TFluentThemeMode): TFluentPalette;

implementation

function FluentPalette(AMode: TFluentThemeMode): TFluentPalette;
begin
  case AMode of
    ftmLight:
      begin
        Result.WindowBackground := RGBToColor($F1, $F3, $F6);
        Result.PanelBackground := RGBToColor($FF, $FF, $FF);
        Result.HeaderBackground := RGBToColor($FF, $FF, $FF);
        Result.FieldBackground := RGBToColor($F5, $F6, $F8);
        Result.Border := RGBToColor($E3, $E5, $EA);
        Result.Text := RGBToColor($20, $21, $24);
        Result.SecondaryText := RGBToColor($5F, $63, $68);
        Result.Accent := RGBToColor($00, $67, $C0);
        Result.Selection := RGBToColor($E5, $F0, $FB);
        Result.Focus := RGBToColor($D7, $E7, $F7);
        Result.Hover := RGBToColor($EF, $F2, $F6);
        Result.Track := RGBToColor($D5, $D9, $E0);
        Result.TagRedText := RGBToColor($B4, $23, $18);
        Result.TagRedBackground := RGBToColor($FD, $E7, $E7);
        Result.TagBlueText := RGBToColor($0B, $5C, $AD);
        Result.TagBlueBackground := RGBToColor($DD, $EB, $FA);
      end;
    ftmDark:
      begin
        Result.WindowBackground := RGBToColor($20, $21, $27);
        Result.PanelBackground := RGBToColor($29, $2B, $33);
        Result.HeaderBackground := RGBToColor($29, $2B, $33);
        Result.FieldBackground := RGBToColor($30, $33, $3C);
        Result.Border := RGBToColor($3A, $3D, $47);
        Result.Text := RGBToColor($F2, $F2, $F2);
        Result.SecondaryText := RGBToColor($B9, $BD, $C8);
        Result.Accent := RGBToColor($60, $CD, $FF);
        Result.Selection := RGBToColor($34, $46, $5B);
        Result.Focus := RGBToColor($3A, $52, $6B);
        Result.Hover := RGBToColor($35, $38, $41);
        Result.Track := RGBToColor($45, $4A, $57);
        Result.TagRedText := RGBToColor($FF, $B4, $AB);
        Result.TagRedBackground := RGBToColor($5A, $2A, $2A);
        Result.TagBlueText := RGBToColor($9E, $D4, $FF);
        Result.TagBlueBackground := RGBToColor($1F, $3F, $5C);
      end;
  end;
end;

end.
