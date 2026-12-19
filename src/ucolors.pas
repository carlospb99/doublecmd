{
   Double Commander
   -------------------------------------------------------------------------
   Color themes unit

   Copyright (C) 2022 Alexander Koblov (alexx2000@mail.ru)

   This program is free software; you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation; either version 2 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.

   You should have received a copy of the GNU General Public License
   along with this program. If not, see <http://www.gnu.org/licenses/>.
}

unit uColors;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, fpjson, DCXmlConfig;

const
  THEME_COUNT = 2;
  DARK_THEME = 'Dark';
  LIGHT_THEME = 'Light';
  THEME_NAME: array[0..Pred(THEME_COUNT)] of String = (LIGHT_THEME, DARK_THEME);

  FLUENT_LIGHT_PANEL = $00FFFFFF;
  FLUENT_LIGHT_FIELD = $00FAF8F7;
  FLUENT_LIGHT_BORDER = $00E8E1DD;
  FLUENT_LIGHT_TEXT = $001A1A1A;
  FLUENT_LIGHT_TEXT2 = $00665C57;
  FLUENT_LIGHT_ACCENT = $00C06700;
  FLUENT_LIGHT_SELECTED = $00FAEDE1;
  FLUENT_LIGHT_FOCUS = $00F5E0CB;
  FLUENT_LIGHT_HOVER = $00F5F0ED;
  FLUENT_LIGHT_HEADER = $00FAF8F7;
  FLUENT_LIGHT_TAG_RED = $001823B4;
  FLUENT_LIGHT_TAG_RED_BG = $00E7E7FD;
  FLUENT_LIGHT_TAG_BLUE = $00AD5C0B;
  FLUENT_LIGHT_TAG_BLUE_BG = $00FAEBDD;

  FLUENT_DARK_PANEL = $00362D2A;
  FLUENT_DARK_FIELD = $00403632;
  FLUENT_DARK_BORDER = $004D413D;
  FLUENT_DARK_TEXT = $00F2F2F2;
  FLUENT_DARK_TEXT2 = $00C8BDB9;
  FLUENT_DARK_ACCENT = $00FFCD60;
  FLUENT_DARK_SELECTED = $0058402A;
  FLUENT_DARK_FOCUS = $006B5135;
  FLUENT_DARK_HOVER = $00463A36;
  FLUENT_DARK_HEADER = $003D3330;
  FLUENT_DARK_TAG_RED = $00ABB4FF;
  FLUENT_DARK_TAG_RED_BG = $002A2A5A;
  FLUENT_DARK_TAG_BLUE = $00FFD49E;
  FLUENT_DARK_TAG_BLUE_BG = $005C3F1F;

type

  TFilePanelColors = record
    CursorBorderColor: TColor;
    ForeColor,
    BackColor,
    BackColor2,
    MarkColor,
    CursorColor,
    CursorText,
    GridLine,
    InactiveCursorColor,
    InactiveMarkColor: TColor;
  end;
  PFilePanelColors = ^TFilePanelColors;

  TFluentColors = record
    PanelColor,
    FieldColor,
    HeaderColor,
    BorderColor,
    TextColor,
    SecondaryTextColor,
    AccentColor,
    SelectedColor,
    FocusColor,
    HoverColor,
    TagRedColor,
    TagRedBackColor,
    TagBlueColor,
    TagBlueBackColor: TColor;
  end;
  PFluentColors = ^TFluentColors;

  TFreeSpaceIndColors = record
    ForeColor,
    BackColor,
    ThresholdForeColor: TColor;
  end;
  PFreeSpaceIndColors = ^TFreeSpaceIndColors;

  TPathColors = record
    ActiveColor,
    ActiveFontColor,
    InactiveColor,
    InactiveFontColor: TColor;
  end;
  PPathColors = ^TPathColors;

  TLogColors = record
     InfoColor,
     ErrorColor,
     SuccessColor: TColor;
   end;
  PLogColors = ^TLogColors;

  TSyncDirsColors = record
    LeftColor,
    RightColor,
    UnknownColor,
    SelectedColor: TColor;
    DirSelectedColor: TColor;
  end;
  PSyncDirsColors = ^TSyncDirsColors;

  TViewerColors = record
    ImageBackColor1,
    ImageBackColor2: TColor;
    BookBackgroundColor,
    BookFontColor: TColor;
  end;
  PViewerColors = ^TViewerColors;

  TDifferColors = record
    AddedColor: TColor;
    DeletedColor: TColor;
    ModifiedColor: TColor;
    ModifiedBinaryColor: TColor;
  end;
  PDifferColors = ^TDifferColors;

  TProgressColors = record
    RunColor1: TColor;
    RunColor2: TColor;
    WaitColor1: TColor;
    WaitColor2: TColor;
    StopColor1: TColor;
    StopColor2: TColor;
  end;
  PProgressColors = ^TProgressColors;

  TTreeViewMenuColors = record
    BackgroundColor: TColor;
    ShortcutColor: TColor;
    NormalTextColor: TColor;
    SecondaryTextColor: TColor;
    FoundTextColor: TColor;
    UnselectableTextColor: TColor;
    CursorColor: TColor;
    ShortcutUnderCursor: TColor;
    NormalTextUnderCursor: TColor;
    SecondaryTextUnderCursor: TColor;
    FoundTextUnderCursor: TColor;
    UnselectableUnderCursor: TColor;
  end;
  PTreeViewMenuColors = ^TTreeViewMenuColors;

  { TColorTheme }

  TColorTheme = class
  public
    Log: TLogColors;
    Path: TPathColors;
    Viewer: TViewerColors;
    Differ: TDifferColors;
    SyncDirs: TSyncDirsColors;
    FilePanel: TFilePanelColors;
    Fluent: TFluentColors;
    ProgressColors: TProgressColors;
    FreeSpaceInd: TFreeSpaceIndColors;
    TreeViewMenu: TTreeViewMenuColors;
  public
    procedure Assign(ATheme: TColorTheme);
  end;

  { TColorThemes }

  TColorThemes = class
  private
    FColors: array[0..Pred(THEME_COUNT)] of TColorTheme;
    FFluentFilePanel: array[0..Pred(THEME_COUNT)] of TFilePanelColors;
    FFluentStyleEnabled: Boolean;
  private
    procedure CreateDefault;
  public
    function Log: PLogColors;
    function Path: PPathColors;
    function Differ: PDifferColors;
    function Viewer: PViewerColors;
    function SyncDirs: PSyncDirsColors;
    function FilePanel: PFilePanelColors;
    function Fluent: PFluentColors;
    function ProgressColors: PProgressColors;
    function FreeSpaceInd: PFreeSpaceIndColors;
    function TreeViewMenu: PTreeViewMenuColors;
    procedure SetFluentStyleEnabled(AEnabled: Boolean);
  public
    constructor Create;
    destructor Destroy; override;
    function Current: TColorTheme;
    class function StyleIndex: Integer;
    procedure LoadFromXml(AConfig: TXmlConfig);
    procedure Save(AConfig: TJSONObject);
    procedure Load(AConfig: TJSONObject);
    function GetTheme(const AName: String): TColorTheme;
  end;

implementation

uses
  DCClassesUtf8, uSynDiffControls, uOSForms, uGlobs;

{ TColorTheme }

procedure TColorTheme.Assign(ATheme: TColorTheme);
begin
  Log:= ATheme.Log;
  Path:= ATheme.Path;
  Differ:= ATheme.Differ;
  Viewer:= ATheme.Viewer;
  SyncDirs:= ATheme.SyncDirs;
  FilePanel:= ATheme.FilePanel;
  Fluent:= ATheme.Fluent;
  FreeSpaceInd:= ATheme.FreeSpaceInd;
  TreeViewMenu:= ATheme.TreeViewMenu;
end;

{ TColorThemes }

function TColorThemes.Log: PLogColors;
begin
  Result:= @Current.Log;
end;

function TColorThemes.Path: PPathColors;
begin
  Result:= @Current.Path;
end;

function TColorThemes.Differ: PDifferColors;
begin
  Result:= @Current.Differ;
end;

function TColorThemes.Viewer: PViewerColors;
begin
  Result:= @Current.Viewer;
end;

function TColorThemes.SyncDirs: PSyncDirsColors;
begin
  Result:= @Current.SyncDirs;
end;

function TColorThemes.FilePanel: PFilePanelColors;
begin
  if FFluentStyleEnabled then
    Result := @FFluentFilePanel[StyleIndex]
  else
    Result:= @Current.FilePanel;
end;

procedure TColorThemes.SetFluentStyleEnabled(AEnabled: Boolean);
var
  I: Integer;
begin
  FFluentStyleEnabled := AEnabled;
  if not AEnabled then
    Exit;

  for I := 0 to Pred(THEME_COUNT) do
  begin
    FFluentFilePanel[I] := FColors[I].FilePanel;
    with FFluentFilePanel[I] do
    begin
      CursorBorderColor := FColors[I].Fluent.AccentColor;
      ForeColor := FColors[I].Fluent.TextColor;
      BackColor := FColors[I].Fluent.PanelColor;
      BackColor2 := FColors[I].Fluent.FieldColor;
      MarkColor := FColors[I].Fluent.AccentColor;
      CursorColor := FColors[I].Fluent.FocusColor;
      CursorText := FColors[I].Fluent.TextColor;
      GridLine := FColors[I].Fluent.BorderColor;
      InactiveCursorColor := FColors[I].Fluent.HoverColor;
      InactiveMarkColor := FColors[I].Fluent.SecondaryTextColor;
    end;
  end;
end;

function TColorThemes.Fluent: PFluentColors;
begin
  Result:= @Current.Fluent;
end;

function TColorThemes.ProgressColors: PProgressColors;
begin
  Result:= @Current.ProgressColors;
end;

function TColorThemes.FreeSpaceInd: PFreeSpaceIndColors;
begin
  Result:= @Current.FreeSpaceInd;
end;

function TColorThemes.TreeViewMenu: PTreeViewMenuColors;
begin
  Result:= @Current.TreeViewMenu;
end;

constructor TColorThemes.Create;
begin
  CreateDefault;
end;

destructor TColorThemes.Destroy;
begin
  FColors[0].Free;
  FColors[1].Free;
  inherited Destroy;
end;

class function TColorThemes.StyleIndex: Integer;
begin
  if DarkStyle then
    Result:= 1
  else begin
    Result:= 0;
  end;
end;

procedure TColorThemes.CreateDefault;
begin
  // Fluent Commander - Light palette.
  // Surfaces: white / soft neutral; accent: Windows Fluent blue.
  FColors[0]:= TColorTheme.Create;

  with FColors[0].FilePanel do
  begin
    CursorBorderColor := RGBToColor(0, 103, 192);
    ForeColor := RGBToColor(30, 30, 30);
    BackColor := RGBToColor(255, 255, 255);
    BackColor2 := RGBToColor(245, 247, 250);
    // Marked files use the Fluent accent; the active row remains a soft
    // blue surface, keeping the two selection states visually distinct.
    MarkColor := RGBToColor(0, 103, 192);
    CursorColor := RGBToColor(222, 235, 249);
    CursorText := RGBToColor(20, 20, 20);
    GridLine := RGBToColor(229, 231, 235);
    InactiveCursorColor := RGBToColor(238, 241, 245);
    InactiveMarkColor := RGBToColor(96, 112, 128);
  end;
  with FColors[0].Fluent do
  begin
    PanelColor := FLUENT_LIGHT_PANEL;
    FieldColor := FLUENT_LIGHT_FIELD;
    HeaderColor := FLUENT_LIGHT_HEADER;
    BorderColor := FLUENT_LIGHT_BORDER;
    TextColor := FLUENT_LIGHT_TEXT;
    SecondaryTextColor := FLUENT_LIGHT_TEXT2;
    AccentColor := FLUENT_LIGHT_ACCENT;
    SelectedColor := FLUENT_LIGHT_SELECTED;
    FocusColor := FLUENT_LIGHT_FOCUS;
    HoverColor := FLUENT_LIGHT_HOVER;
    TagRedColor := FLUENT_LIGHT_TAG_RED;
    TagRedBackColor := FLUENT_LIGHT_TAG_RED_BG;
    TagBlueColor := FLUENT_LIGHT_TAG_BLUE;
    TagBlueBackColor := FLUENT_LIGHT_TAG_BLUE_BG;
  end;
  with FColors[0].Path do
  begin
    ActiveColor := RGBToColor(0, 103, 192);
    ActiveFontColor := RGBToColor(255, 255, 255);
    InactiveColor := RGBToColor(245, 247, 250);
    InactiveFontColor := RGBToColor(55, 55, 55);
  end;
  with FColors[0].FreeSpaceInd do
  begin
    ForeColor := RGBToColor(30, 30, 30);
    BackColor := RGBToColor(245, 247, 250);
    ThresholdForeColor := RGBToColor(196, 43, 28);
  end;
  with FColors[0].Log do
  begin
    InfoColor:= RGBToColor(0, 103, 192);
    ErrorColor:= RGBToColor(196, 43, 28);
    SuccessColor:= RGBToColor(16, 124, 16);
  end;
  with FColors[0].SyncDirs do
  begin
    LeftColor:= RGBToColor(16, 124, 16);
    RightColor:= RGBToColor(0, 103, 192);
    UnknownColor:= RGBToColor(196, 43, 28);
    SelectedColor:= RGBToColor(222, 235, 249);
    DirSelectedColor:= RGBToColor(16, 124, 16);
  end;
  with FColors[0].Viewer do
  begin
    ImageBackColor1 := RGBToColor(255, 255, 255);
    ImageBackColor2 := clDefault;
    BookBackgroundColor := RGBToColor(255, 255, 255);
    BookFontColor := RGBToColor(30, 30, 30);
  end;
  with FColors[0].Differ do
  begin
    AddedColor := RGBToColor(225, 244, 225);
    DeletedColor := RGBToColor(253, 232, 230);
    ModifiedColor := RGBToColor(222, 235, 249);
    ModifiedBinaryColor := RGBToColor(196, 43, 28);
  end;
  with FColors[0].ProgressColors do
  begin
    RunColor1:= RGBToColor(210, 240, 210);
    RunColor2:= RGBToColor(16, 124, 16);
    WaitColor1:= RGBToColor(255, 242, 204);
    WaitColor2:= RGBToColor(202, 145, 0);
    StopColor1:= RGBToColor(253, 232, 230);
    StopColor2:= RGBToColor(196, 43, 28);
  end;
  with FColors[0].TreeViewMenu do
  begin
    BackgroundColor := RGBToColor(250, 250, 250);
    ShortcutColor := RGBToColor(196, 43, 28);
    NormalTextColor := RGBToColor(30, 30, 30);
    SecondaryTextColor := RGBToColor(96, 96, 96);
    FoundTextColor := RGBToColor(0, 103, 192);
    UnselectableTextColor := RGBToColor(140, 140, 140);
    CursorColor := RGBToColor(0, 103, 192);
    ShortcutUnderCursor := RGBToColor(255, 255, 255);
    NormalTextUnderCursor := RGBToColor(255, 255, 255);
    SecondaryTextUnderCursor := RGBToColor(235, 245, 255);
    FoundTextUnderCursor := RGBToColor(255, 242, 204);
    UnselectableUnderCursor := RGBToColor(220, 220, 220);
  end;

  // Fluent Commander - Dark palette.
  FColors[1]:= TColorTheme.Create;

  with FColors[1].FilePanel do
  begin
    CursorBorderColor := RGBToColor(96, 205, 255);
    ForeColor := RGBToColor(243, 243, 243);
    BackColor := RGBToColor(32, 32, 32);
    BackColor2 := RGBToColor(41, 41, 41);
    // Use a luminous accent for marked files against dark surfaces.
    MarkColor := RGBToColor(96, 205, 255);
    CursorColor := RGBToColor(55, 55, 55);
    CursorText := RGBToColor(255, 255, 255);
    GridLine := RGBToColor(58, 58, 58);
    InactiveCursorColor := RGBToColor(48, 48, 48);
    InactiveMarkColor := RGBToColor(145, 160, 175);
  end;
  with FColors[1].Fluent do
  begin
    PanelColor := FLUENT_DARK_PANEL;
    FieldColor := FLUENT_DARK_FIELD;
    HeaderColor := FLUENT_DARK_HEADER;
    BorderColor := FLUENT_DARK_BORDER;
    TextColor := FLUENT_DARK_TEXT;
    SecondaryTextColor := FLUENT_DARK_TEXT2;
    AccentColor := FLUENT_DARK_ACCENT;
    SelectedColor := FLUENT_DARK_SELECTED;
    FocusColor := FLUENT_DARK_FOCUS;
    HoverColor := FLUENT_DARK_HOVER;
    TagRedColor := FLUENT_DARK_TAG_RED;
    TagRedBackColor := FLUENT_DARK_TAG_RED_BG;
    TagBlueColor := FLUENT_DARK_TAG_BLUE;
    TagBlueBackColor := FLUENT_DARK_TAG_BLUE_BG;
  end;
  with FColors[1].Path do
  begin
    // Use a brighter accent on dark surfaces to preserve clear visual contrast.
    ActiveColor := RGBToColor(70, 160, 230);
    ActiveFontColor := RGBToColor(255, 255, 255);
    InactiveColor := RGBToColor(41, 41, 41);
    InactiveFontColor := RGBToColor(220, 220, 220);
  end;
  with FColors[1].FreeSpaceInd do
  begin
    ForeColor := RGBToColor(243, 243, 243);
    BackColor := RGBToColor(41, 41, 41);
    ThresholdForeColor := RGBToColor(255, 153, 164);
  end;
  with FColors[1].Log do
  begin
    InfoColor:= RGBToColor(96, 205, 255);
    ErrorColor:= RGBToColor(255, 153, 164);
    SuccessColor:= RGBToColor(108, 203, 95);
  end;
  with FColors[1].SyncDirs do
  begin
    LeftColor:= RGBToColor(108, 203, 95);
    RightColor:= RGBToColor(96, 205, 255);
    UnknownColor:= RGBToColor(255, 153, 164);
    SelectedColor:= RGBToColor(55, 55, 55);
    DirSelectedColor:= RGBToColor(108, 203, 95);
  end;
  with FColors[1].Viewer do
  begin
    ImageBackColor1 := RGBToColor(32, 32, 32);
    ImageBackColor2 := clDefault;
    BookBackgroundColor := RGBToColor(24, 24, 24);
    BookFontColor := RGBToColor(243, 243, 243);
  end;
  with FColors[1].Differ do
  begin
    AddedColor := RGBToColor(38, 66, 42);
    DeletedColor := RGBToColor(78, 42, 45);
    ModifiedColor := RGBToColor(38, 55, 72);
    ModifiedBinaryColor := RGBToColor(255, 153, 164);
  end;
  with FColors[1].ProgressColors do
  begin
    RunColor1:= RGBToColor(43, 83, 43);
    RunColor2:= RGBToColor(108, 203, 95);
    WaitColor1:= RGBToColor(91, 72, 31);
    WaitColor2:= RGBToColor(202, 145, 0);
    StopColor1:= RGBToColor(78, 42, 45);
    StopColor2:= RGBToColor(255, 153, 164);
  end;
  with FColors[1].TreeViewMenu do
  begin
    BackgroundColor := RGBToColor(37, 37, 37);
    ShortcutColor := RGBToColor(255, 153, 164);
    NormalTextColor := RGBToColor(243, 243, 243);
    SecondaryTextColor := RGBToColor(170, 170, 170);
    FoundTextColor := RGBToColor(96, 205, 255);
    UnselectableTextColor := RGBToColor(125, 125, 125);
    CursorColor := RGBToColor(0, 103, 192);
    ShortcutUnderCursor := RGBToColor(255, 255, 255);
    NormalTextUnderCursor := RGBToColor(255, 255, 255);
    SecondaryTextUnderCursor := RGBToColor(225, 240, 255);
    FoundTextUnderCursor := RGBToColor(255, 230, 160);
    UnselectableUnderCursor := RGBToColor(170, 170, 170);
  end;
end;
procedure TColorThemes.LoadFromXml(AConfig: TXmlConfig);
var
  Root, Node: TXmlNode;
  ColorTheme: TColorTheme;
  LoadedConfigVersion: Integer;
begin
  with AConfig do
  begin
    Root := RootNode;

    LoadedConfigVersion := GetAttr(Root, 'ConfigVersion', ConfigVersion);

    if (LoadedConfigVersion >= 14) then Exit;

    ColorTheme:= Current;

    { Colors }
    Node := Root.FindNode('Colors');
    if Assigned(Node) then
    begin
      with ColorTheme.FilePanel do
      begin
        CursorBorderColor:= GetValue(Node, 'CursorBorderColor', CursorBorderColor);
        ForeColor:= GetValue(Node, 'Foreground', ForeColor);
        BackColor:= GetValue(Node, 'Background', BackColor);
        BackColor2:= GetValue(Node, 'Background2', BackColor2);
        MarkColor:= GetValue(Node, 'Mark', MarkColor);
        CursorColor:= GetValue(Node, 'Cursor', CursorColor);
        CursorText:= GetValue(Node, 'CursorText', CursorText);
        InactiveCursorColor:= GetValue(Node, 'InactiveCursor', InactiveCursorColor);
        InactiveMarkColor:= GetValue(Node, 'InactiveMark', InactiveMarkColor);
      end;
      with ColorTheme.Path do
      begin
        ActiveColor := GetValue(Node, 'PathLabel/ActiveColor', ActiveColor);
        ActiveFontColor := GetValue(Node, 'PathLabel/ActiveFontColor', ActiveFontColor);
        InactiveColor := GetValue(Node, 'PathLabel/InactiveColor', InactiveColor);
        InactiveFontColor := GetValue(Node, 'PathLabel/InactiveFontColor', InactiveFontColor);
      end;
      with ColorTheme.FreeSpaceInd do
      begin
        ForeColor := GetValue(Node, 'FreeSpaceIndicator/ForeColor', ForeColor);
        BackColor := GetValue(Node, 'FreeSpaceIndicator/BackColor', BackColor);
        ThresholdForeColor := GetValue(Node, 'FreeSpaceIndicator/ThresholdForeColor', ThresholdForeColor);
      end;
      with ColorTheme.Log do
      begin
        InfoColor:= GetValue(Node, 'LogWindow/Info', InfoColor);
        ErrorColor:= GetValue(Node, 'LogWindow/Error', ErrorColor);
        SuccessColor:= GetValue(Node, 'LogWindow/Success', SuccessColor);
      end;
    end;

    { Differ }
    Node:= Root.FindNode('Differ/Colors');
    if Assigned(Node) then
    begin
      with ColorTheme.Differ do
      begin
        AddedColor := GetValue(Node, 'Added', AddedColor);
        DeletedColor := GetValue(Node, 'Deleted', DeletedColor);
        ModifiedColor := GetValue(Node, 'Modified', ModifiedColor);
        Node := FindNode(Node, 'Colors/Binary');
        if Assigned(Node) then begin
          ModifiedBinaryColor := GetValue(Node, 'Modified', ModifiedBinaryColor);
        end;
      end;
    end;

    { Viewer }
    Node := Root.FindNode('Viewer');
    if Assigned(Node) then
    begin
      with ColorTheme.Viewer do
      begin
        ImageBackColor1:= GetValue(Node, 'ImageBackColor1', ImageBackColor1);
        ImageBackColor2:= GetValue(Node, 'ImageBackColor2', ImageBackColor2);
        BookBackgroundColor := GetValue(Node, 'BackgroundColor', BookBackgroundColor);
        BookFontColor := GetValue(Node, 'FontColor', BookFontColor);
      end;
    end;

    { Tree View Menu }
    Node := Root.FindNode('TreeViewMenu');
    if Assigned(Node) then
    begin
      with ColorTheme.TreeViewMenu do
      begin
        BackgroundColor := GetValue(Node, 'BackgroundColor', BackgroundColor);
        ShortcutColor := GetValue(Node, 'ShortcutColor', ShortcutColor);
        NormalTextColor := GetValue(Node, 'NormalTextColor', NormalTextColor);
        SecondaryTextColor := GetValue(Node, 'SecondaryTextColor', SecondaryTextColor);
        FoundTextColor := GetValue(Node, 'FoundTextColor', FoundTextColor);
        UnselectableTextColor := GetValue(Node, 'UnselectableTextColor', UnselectableTextColor);
        CursorColor := GetValue(Node, 'CursorColor', CursorColor);
        ShortcutUnderCursor := GetValue(Node, 'ShortcutUnderCursor', ShortcutUnderCursor);
        NormalTextUnderCursor := GetValue(Node, 'NormalTextUnderCursor', NormalTextUnderCursor);
        SecondaryTextUnderCursor := GetValue(Node, 'SecondaryTextUnderCursor', SecondaryTextUnderCursor);
        FoundTextUnderCursor := GetValue(Node, 'FoundTextUnderCursor', FoundTextUnderCursor);
        UnselectableUnderCursor := GetValue(Node, 'UnselectableUnderCursor', UnselectableUnderCursor);
      end;
    end;
  end;
end;

procedure TColorThemes.Save(AConfig: TJSONObject);
var
  Index: Integer;
  Theme: TJSONObject;
  Themes: TJSONArray;
  Group: TJSONObject;
  ColorTheme: TColorTheme;
begin
  if AConfig.Find('Styles', Themes) then
    Themes.Clear
  else begin
    Themes:= TJSONArray.Create;
    AConfig.Add('Styles', Themes);
  end;

  for Index:= 0 to High(FColors) do
  begin
    ColorTheme:= FColors[Index];

    Theme:= TJSONObject.Create;
    Themes.Add(Theme);

    Theme.Add('Name', THEME_NAME[Index]);

    Group:= TJSONObject.Create;
    Theme.Add('FilePanel', Group);

    Group.Add('CursorBorderColor', ColorTheme.FilePanel.CursorBorderColor);
    Group.Add('ForeColor', ColorTheme.FilePanel.ForeColor);
    Group.Add('BackColor', ColorTheme.FilePanel.BackColor);
    Group.Add('BackColor2', ColorTheme.FilePanel.BackColor2);
    Group.Add('MarkColor', ColorTheme.FilePanel.MarkColor);
    Group.Add('CursorColor', ColorTheme.FilePanel.CursorColor);
    Group.Add('CursorText', ColorTheme.FilePanel.CursorText);
    Group.Add('GridLine', ColorTheme.FilePanel.GridLine);
    Group.Add('InactiveCursorColor', ColorTheme.FilePanel.InactiveCursorColor);
    Group.Add('InactiveMarkColor', ColorTheme.FilePanel.InactiveMarkColor);

    Group:= TJSONObject.Create;
    Theme.Add('Fluent', Group);

    Group.Add('PanelColor', ColorTheme.Fluent.PanelColor);
    Group.Add('FieldColor', ColorTheme.Fluent.FieldColor);
    Group.Add('HeaderColor', ColorTheme.Fluent.HeaderColor);
    Group.Add('BorderColor', ColorTheme.Fluent.BorderColor);
    Group.Add('TextColor', ColorTheme.Fluent.TextColor);
    Group.Add('SecondaryTextColor', ColorTheme.Fluent.SecondaryTextColor);
    Group.Add('AccentColor', ColorTheme.Fluent.AccentColor);
    Group.Add('SelectedColor', ColorTheme.Fluent.SelectedColor);
    Group.Add('FocusColor', ColorTheme.Fluent.FocusColor);
    Group.Add('HoverColor', ColorTheme.Fluent.HoverColor);
    Group.Add('TagRedColor', ColorTheme.Fluent.TagRedColor);
    Group.Add('TagRedBackColor', ColorTheme.Fluent.TagRedBackColor);
    Group.Add('TagBlueColor', ColorTheme.Fluent.TagBlueColor);
    Group.Add('TagBlueBackColor', ColorTheme.Fluent.TagBlueBackColor);

    Group:= TJSONObject.Create;
    Theme.Add('FreeSpaceIndicator', Group);

    Group.Add('ForeColor', ColorTheme.FreeSpaceInd.ForeColor);
    Group.Add('BackColor', ColorTheme.FreeSpaceInd.BackColor);
    Group.Add('ThresholdForeColor', ColorTheme.FreeSpaceInd.ThresholdForeColor);

    Group:= TJSONObject.Create;
    Theme.Add('Path', Group);

    Group.Add('ActiveColor', ColorTheme.Path.ActiveColor);
    Group.Add('ActiveFontColor', ColorTheme.Path.ActiveFontColor);
    Group.Add('InactiveColor', ColorTheme.Path.InactiveColor);
    Group.Add('InactiveFontColor', ColorTheme.Path.InactiveFontColor);

    Group:= TJSONObject.Create;
    Theme.Add('Log', Group);

    Group.Add('InfoColor', ColorTheme.Log.InfoColor);
    Group.Add('ErrorColor', ColorTheme.Log.ErrorColor);
    Group.Add('SuccessColor', ColorTheme.Log.SuccessColor);

    Group:= TJSONObject.Create;
    Theme.Add('SyncDirs', Group);

    Group.Add('LeftColor', ColorTheme.SyncDirs.LeftColor);
    Group.Add('RightColor', ColorTheme.SyncDirs.RightColor);
    Group.Add('UnknownColor', ColorTheme.SyncDirs.UnknownColor);
    Group.Add('SelectedColor', ColorTheme.SyncDirs.SelectedColor);
    Group.Add('DirSelectedColor', ColorTheme.SyncDirs.DirSelectedColor);

    Group:= TJSONObject.Create;
    Theme.Add('Viewer', Group);

    Group.Add('ImageBackColor1', ColorTheme.Viewer.ImageBackColor1);
    Group.Add('ImageBackColor2', ColorTheme.Viewer.ImageBackColor2);
    Group.Add('BookBackgroundColor', ColorTheme.Viewer.BookBackgroundColor);
    Group.Add('BookFontColor', ColorTheme.Viewer.BookFontColor);

    Group:= TJSONObject.Create;
    Theme.Add('Differ', Group);

    Group.Add('AddedColor', ColorTheme.Differ.AddedColor);
    Group.Add('DeletedColor', ColorTheme.Differ.DeletedColor);
    Group.Add('ModifiedColor', ColorTheme.Differ.ModifiedColor);
    Group.Add('ModifiedBinaryColor', ColorTheme.Differ.ModifiedBinaryColor);

    Group:= TJSONObject.Create;
    Theme.Add('ProgressBar', Group);

    with ColorTheme.ProgressColors do
    begin
      Group.Add('RunColor1', RunColor1);
      Group.Add('RunColor2', RunColor2);
      Group.Add('WaitColor1', WaitColor1);
      Group.Add('WaitColor2', WaitColor2);
      Group.Add('StopColor1', StopColor1);
      Group.Add('StopColor2', StopColor2);
    end;

    Group:= TJSONObject.Create;
    Theme.Add('TreeViewMenu', Group);

    Group.Add('BackgroundColor', ColorTheme.TreeViewMenu.BackgroundColor);
    Group.Add('ShortcutColor', ColorTheme.TreeViewMenu.ShortcutColor);
    Group.Add('NormalTextColor', ColorTheme.TreeViewMenu.NormalTextColor);
    Group.Add('SecondaryTextColor', ColorTheme.TreeViewMenu.SecondaryTextColor);
    Group.Add('FoundTextColor', ColorTheme.TreeViewMenu.FoundTextColor);
    Group.Add('UnselectableTextColor', ColorTheme.TreeViewMenu.UnselectableTextColor);
    Group.Add('CursorColor', ColorTheme.TreeViewMenu.CursorColor);
    Group.Add('ShortcutUnderCursor', ColorTheme.TreeViewMenu.ShortcutUnderCursor);
    Group.Add('NormalTextUnderCursor', ColorTheme.TreeViewMenu.NormalTextUnderCursor);
    Group.Add('SecondaryTextUnderCursor', ColorTheme.TreeViewMenu.SecondaryTextUnderCursor);
    Group.Add('FoundTextUnderCursor', ColorTheme.TreeViewMenu.FoundTextUnderCursor);
    Group.Add('UnselectableUnderCursor', ColorTheme.TreeViewMenu.UnselectableUnderCursor);
  end;
end;

procedure TColorThemes.Load(AConfig: TJSONObject);
var
  AName: String;
  Index: Integer;
  Theme: TJSONObject;
  Themes: TJSONArray;
  Group: TJSONObject;
  Empty: TJSONObject;
  ColorTheme: TColorTheme;
begin
  Themes:= AConfig.Get('Styles', TJSONArray(nil));

  if Assigned(Themes) then
  try
    Empty:= TJSONObject.Create;
    for Index:= 0 to Themes.Count - 1 do
    begin
      Theme:= Themes.Objects[Index];
      AName:= Theme.Get('Name', EmptyStr);

      ColorTheme:= GetTheme(AName);
      if (ColorTheme = nil) then Continue;

      Group:= Theme.Get('FilePanel', Empty);
      with ColorTheme.FilePanel do
      begin
        CursorBorderColor:= Group.Get('CursorBorderColor', CursorBorderColor);
        ForeColor:= Group.Get('ForeColor', ForeColor);
        BackColor:= Group.Get('BackColor', BackColor);
        BackColor2:= Group.Get('BackColor2', BackColor2);
        MarkColor:= Group.Get('MarkColor', MarkColor);
        CursorColor:= Group.Get('CursorColor', CursorColor);
        CursorText:= Group.Get('CursorText', CursorText);
        GridLine:= Group.Get('GridLine', GridLine);
        InactiveCursorColor:= Group.Get('InactiveCursorColor', InactiveCursorColor);
        InactiveMarkColor:= Group.Get('InactiveMarkColor', InactiveMarkColor);
      end;
      Group:= Theme.Get('Fluent', Empty);
      with ColorTheme.Fluent do
      begin
        PanelColor:= Group.Get('PanelColor', PanelColor);
        FieldColor:= Group.Get('FieldColor', FieldColor);
        HeaderColor:= Group.Get('HeaderColor', HeaderColor);
        BorderColor:= Group.Get('BorderColor', BorderColor);
        TextColor:= Group.Get('TextColor', TextColor);
        SecondaryTextColor:= Group.Get('SecondaryTextColor', SecondaryTextColor);
        AccentColor:= Group.Get('AccentColor', AccentColor);
        SelectedColor:= Group.Get('SelectedColor', SelectedColor);
        FocusColor:= Group.Get('FocusColor', FocusColor);
        HoverColor:= Group.Get('HoverColor', HoverColor);
        TagRedColor:= Group.Get('TagRedColor', TagRedColor);
        TagRedBackColor:= Group.Get('TagRedBackColor', TagRedBackColor);
        TagBlueColor:= Group.Get('TagBlueColor', TagBlueColor);
        TagBlueBackColor:= Group.Get('TagBlueBackColor', TagBlueBackColor);
      end;
      Group:= Theme.Get('FreeSpaceIndicator', Empty);
      with ColorTheme.FreeSpaceInd do
      begin
        ForeColor:= Group.Get('ForeColor', ForeColor);
        BackColor:= Group.Get('BackColor', BackColor);
        ThresholdForeColor:= Group.Get('ThresholdForeColor', ThresholdForeColor);
      end;
      Group:= Theme.Get('Path', Empty);
      with ColorTheme.Path do
      begin
        ActiveColor:= Group.Get('ActiveColor', ActiveColor);
        ActiveFontColor:= Group.Get('ActiveFontColor', ActiveFontColor);
        InactiveColor:= Group.Get('InactiveColor', InactiveColor);
        InactiveFontColor:= Group.Get('InactiveFontColor', InactiveFontColor);
      end;
      Group:= Theme.Get('Log', Empty);
      with ColorTheme.Log do
      begin
        InfoColor:= Group.Get('InfoColor', InfoColor);
        ErrorColor:= Group.Get('ErrorColor', ErrorColor);
        SuccessColor:= Group.Get('SuccessColor', SuccessColor);
      end;
      Group:= Theme.Get('SyncDirs', Empty);
      with ColorTheme.SyncDirs do
      begin
        LeftColor:= Group.Get('LeftColor', LeftColor);
        RightColor:= Group.Get('RightColor', RightColor);
        UnknownColor:= Group.Get('UnknownColor', UnknownColor);
        SelectedColor:= Group.Get('SelectedColor', SelectedColor);
        DirSelectedColor:= Group.Get('DirSelectedColor', DirSelectedColor);
      end;
      Group:= Theme.Get('Viewer', Empty);
      with ColorTheme.Viewer do
      begin
        ImageBackColor1:= Group.Get('ImageBackColor1', ImageBackColor1);
        ImageBackColor2:= Group.Get('ImageBackColor2', ImageBackColor2);
        BookBackgroundColor:= Group.Get('BookBackgroundColor', BookBackgroundColor);
        BookFontColor:= Group.Get('BookFontColor', BookFontColor);
      end;
      Group:= Theme.Get('Differ', Empty);
      with ColorTheme.Differ do
      begin
        AddedColor:= Group.Get('AddedColor', AddedColor);
        DeletedColor:= Group.Get('DeletedColor', DeletedColor);
        ModifiedColor:= Group.Get('ModifiedColor', ModifiedColor);
        ModifiedBinaryColor:= Group.Get('ModifiedBinaryColor', ModifiedBinaryColor);
      end;
      Group:= Theme.Get('ProgressBar', Empty);
      with ColorTheme.ProgressColors do
      begin
        RunColor1:= Group.Get('RunColor1', RunColor1);
        RunColor2:= Group.Get('RunColor2', RunColor2);
        WaitColor1:= Group.Get('WaitColor1', WaitColor1);
        WaitColor2:= Group.Get('WaitColor2', WaitColor2);
        StopColor1:= Group.Get('StopColor1', StopColor1);
        StopColor2:= Group.Get('StopColor2', StopColor2);
      end;
      Group:= Theme.Get('TreeViewMenu', Empty);
      with ColorTheme.TreeViewMenu do
      begin
        BackgroundColor:= Group.Get('BackgroundColor', BackgroundColor);
        ShortcutColor:= Group.Get('ShortcutColor', ShortcutColor);
        NormalTextColor:= Group.Get('NormalTextColor', NormalTextColor);
        SecondaryTextColor:= Group.Get('SecondaryTextColor', SecondaryTextColor);
        FoundTextColor:= Group.Get('FoundTextColor', FoundTextColor);
        UnselectableTextColor:= Group.Get('UnselectableTextColor', UnselectableTextColor);
        CursorColor:= Group.Get('CursorColor', CursorColor);
        ShortcutUnderCursor:= Group.Get('ShortcutUnderCursor', ShortcutUnderCursor);
        NormalTextUnderCursor:= Group.Get('NormalTextUnderCursor', NormalTextUnderCursor);
        SecondaryTextUnderCursor:= Group.Get('SecondaryTextUnderCursor', SecondaryTextUnderCursor);
        FoundTextUnderCursor:= Group.Get('FoundTextUnderCursor', FoundTextUnderCursor);
        UnselectableUnderCursor:= Group.Get('UnselectableUnderCursor', UnselectableUnderCursor);
      end;
    end;
  finally
    Empty.Free;
  end;
end;

function TColorThemes.GetTheme(const AName: String): TColorTheme;
begin
  if (AName = LIGHT_THEME) then
    Result:= FColors[0]
  else if (AName = DARK_THEME) then
    Result:= FColors[1]
  else begin
    Result:= nil;
  end;
end;

function TColorThemes.Current: TColorTheme;
begin
  if DarkStyle then
    Result:= FColors[1]
  else begin
    Result:= FColors[0];
  end;
end;

end.

