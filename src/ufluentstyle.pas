{
  Double Commander
  -------------------------------------------------------------------------
  Fluent visual foundation.

  This unit owns shared DPI-aware metrics and primitive surface drawing.
  Higher-level Fluent controls must use these primitives rather than
  implementing their own rounded geometry and border handling.
}

unit uFluentStyle;

{$mode objfpc}{$H+}

interface

uses
  Classes, Types, Graphics, Controls, LCLIntf;

type
  TFluentFontRole = (ffrPrimary, ffrSecondary, ffrTag);

  TFluentTypography = record
    Family: String;
    PrimarySize: Integer;
    SecondarySize: Integer;
    TagSize: Integer;
  end;

  TFluentMetrics = record
    WindowRadiusX: Integer;
    WindowRadiusY: Integer;
    WindowBorderWidth: Integer;
    TitleBarHeight: Integer;
    MenuBarHeight: Integer;
    ToolbarHeight: Integer;
    ToolbarButtonSize: Integer;
    ToolbarButtonRadius: Integer;
    ToolbarIconSize: Integer;
    ToolbarSeparatorHeight: Integer;
    PanelOuterPadding: Integer;
    PanelGap: Integer;
    BorderWidth: Integer;
    PanelRadiusX: Integer;
    PanelRadiusY: Integer;
    TabHeight: Integer;
    TabRadiusX: Integer;
    TabRadiusY: Integer;
    TabHorizontalPadding: Integer;
    TabGap: Integer;
    TabTextRightPadding: Integer;
    TabAccentHeight: Integer;
    TabAddButtonWidth: Integer;
    TabAddButtonHeight: Integer;
    TabAddButtonGap: Integer;
    TabAddButtonInset: Integer;
    TabStripHorizontalInset: Integer;
    TabMaxWidth: Integer;
    TabScrollReservedWidth: Integer;
    TabScrollAddGap: Integer;
    TabScrollRightInset: Integer;
    TabScrollVerticalInset: Integer;
    TabScrollButtonWidth: Integer;
    TabScrollButtonGap: Integer;
    TabScrollGlyphInset: Integer;
    TabScrollGlyphVerticalInset: Integer;
    PathMarginHorizontal: Integer;
    PathMarginVertical: Integer;
    PathHeight: Integer;
    PathRadiusX: Integer;
    PathRadiusY: Integer;
    PathPaddingLeft: Integer;
    PathSegmentGap: Integer;
    PathChevronSize: Integer;
    ColumnHeaderHeight: Integer;
    ColumnHeaderHorizontalPadding: Integer;
    ColumnHeaderSortIconGap: Integer;
    FileRowHeight: Integer;
    FileRowVerticalMargin: Integer;
    FileSelectionSlotWidth: Integer;
    FileSelectionBoxSize: Integer;
    FileSelectionBoxRadius: Integer;
    FileRowRadiusX: Integer;
    FileRowRadiusY: Integer;
    FileRowHorizontalMargin: Integer;
    FileRowHorizontalPadding: Integer;
    FileIconSize: Integer;
    FileRowFocusIndicatorWidth: Integer;
    TagFontSize: Integer;
    TagHorizontalPadding: Integer;
    TagVerticalPadding: Integer;
    TagRadius: Integer;
    PanelFooterHeight: Integer;
    CommandLineAreaHeight: Integer;
    CommandLineHeight: Integer;
    CommandLineRadius: Integer;
    FunctionBarHeight: Integer;
    FunctionBarBottomPadding: Integer;
    FunctionButtonHeight: Integer;
    FunctionButtonRadius: Integer;
    FunctionButtonHorizontalPadding: Integer;
    FunctionButtonIconLabelGap: Integer;
    FunctionKeyLabelWidth: Integer;
    FunctionKeyLabelCaptionGap: Integer;
    FunctionButtonGap: Integer;
    PanelFooterHorizontalPadding: Integer;
    StatusBarHeight: Integer;
    StatusBarHorizontalPadding: Integer;
    SearchFieldWidth: Integer;
    SearchFieldHeight: Integer;
    SearchFieldRadius: Integer;
    SearchIconSize: Integer;
    SearchIconLeftPadding: Integer;
    SearchTextGap: Integer;
    SearchTextRightPadding: Integer;
    SearchEditHeight: Integer;
    ThemeButtonWidth: Integer;
    ThemeButtonHeight: Integer;
    ThemeButtonRadius: Integer;
    ThemeButtonGap: Integer;
    BaseFontSize: Integer;
    SecondaryFontSize: Integer;
  end;

function FluentScaleX(AValue: Integer): Integer; inline;
function FluentScaleY(AValue: Integer): Integer; inline;
function FluentMetrics: TFluentMetrics;
function FluentTypography: TFluentTypography;
procedure FluentApplyFont(AFont: TFont; ARole: TFluentFontRole);


implementation

function FluentTypography: TFluentTypography;
begin
  Result.Family := 'Segoe UI Variable';
  Result.PrimarySize := 10;
  Result.SecondarySize := 9;
  Result.TagSize := 8;
end;

procedure FluentApplyFont(AFont: TFont; ARole: TFluentFontRole);
var
  Typography: TFluentTypography;
begin
  if not Assigned(AFont) then Exit;
  Typography := FluentTypography;
  AFont.Name := Typography.Family;
  AFont.Style := [];
  case ARole of
    ffrPrimary: AFont.Size := Typography.PrimarySize;
    ffrSecondary: AFont.Size := Typography.SecondarySize;
    ffrTag: AFont.Size := Typography.TagSize;
  end;
end;

function FluentScaleX(AValue: Integer): Integer; inline;
begin
  Result := ScaleX(AValue, 96);
end;

function FluentScaleY(AValue: Integer): Integer; inline;
begin
  Result := ScaleY(AValue, 96);
end;

function FluentMetrics: TFluentMetrics;
begin
  { Values are the 100% dimensions from the approved HTML reference.
    Font sizes are expressed in points because TFont.Size uses points. }
  Result.WindowRadiusX := FluentScaleX(10);
  Result.WindowRadiusY := FluentScaleY(10);
  Result.WindowBorderWidth := FluentScaleX(1);
  Result.TitleBarHeight := FluentScaleY(36);
  Result.MenuBarHeight := FluentScaleY(30);
  Result.ToolbarHeight := FluentScaleY(48);
  Result.ToolbarButtonSize := FluentScaleX(36);
  Result.ToolbarButtonRadius := FluentScaleX(8);
  Result.ToolbarIconSize := FluentScaleX(16);
  Result.ToolbarSeparatorHeight := FluentScaleY(22);
  Result.PanelOuterPadding := FluentScaleX(12);
  Result.PanelGap := FluentScaleX(12);
  Result.BorderWidth := FluentScaleX(1);
  Result.PanelRadiusX := FluentScaleX(10);
  Result.PanelRadiusY := FluentScaleY(10);
  Result.TabHeight := FluentScaleY(34);
  Result.TabRadiusX := FluentScaleX(8);
  Result.TabRadiusY := FluentScaleY(8);
  Result.TabHorizontalPadding := FluentScaleX(14);
  Result.TabGap := FluentScaleX(2);
  Result.TabTextRightPadding := FluentScaleX(14);
  Result.TabAccentHeight := FluentScaleY(2);
  Result.TabAddButtonWidth := FluentScaleX(28);
  Result.TabAddButtonHeight := FluentScaleY(30);
  Result.TabAddButtonGap := FluentScaleX(2);
  Result.TabAddButtonInset := FluentScaleY(4);
  Result.TabStripHorizontalInset := FluentScaleX(8);
  Result.TabMaxWidth := FluentScaleX(240);
  Result.TabScrollReservedWidth := FluentScaleX(44);
  Result.TabScrollAddGap := FluentScaleX(6);
  Result.TabScrollRightInset := FluentScaleX(2);
  Result.TabScrollVerticalInset := FluentScaleY(4);
  Result.TabScrollButtonWidth := FluentScaleX(20);
  Result.TabScrollButtonGap := FluentScaleX(2);
  Result.TabScrollGlyphInset := FluentScaleX(6);
  Result.TabScrollGlyphVerticalInset := FluentScaleY(4);
  Result.PathMarginHorizontal := FluentScaleX(10);
  Result.PathMarginVertical := FluentScaleY(8);
  Result.PathHeight := FluentScaleY(32);
  Result.PathRadiusX := FluentScaleX(8);
  Result.PathRadiusY := FluentScaleY(8);
  Result.PathPaddingLeft := FluentScaleX(12);
  Result.PathSegmentGap := FluentScaleX(4);
  Result.PathChevronSize := FluentScaleX(12);
  Result.ColumnHeaderHeight := FluentScaleY(28);
  Result.ColumnHeaderHorizontalPadding := FluentScaleX(14);
  Result.ColumnHeaderSortIconGap := FluentScaleX(6);
  Result.FileRowHeight := FluentScaleY(35);
  Result.FileRowVerticalMargin := FluentScaleY(1);
  Result.FileSelectionSlotWidth := FluentScaleX(32);
  Result.FileSelectionBoxSize := FluentScaleX(16);
  Result.FileSelectionBoxRadius := FluentScaleX(4);
  Result.FileRowRadiusX := FluentScaleX(6);
  Result.FileRowRadiusY := FluentScaleY(6);
  Result.FileRowHorizontalMargin := FluentScaleX(6);
  Result.FileRowHorizontalPadding := FluentScaleX(8);
  Result.FileIconSize := FluentScaleX(20);
  Result.FileRowFocusIndicatorWidth := FluentScaleX(3);
  Result.TagFontSize := 8;
  Result.TagHorizontalPadding := FluentScaleX(8);
  Result.TagVerticalPadding := FluentScaleY(2);
  Result.TagRadius := FluentScaleY(10);
  Result.PanelFooterHeight := FluentScaleY(26);
  Result.CommandLineAreaHeight := FluentScaleY(44);
  Result.CommandLineHeight := FluentScaleY(32);
  Result.CommandLineRadius := FluentScaleY(8);
  Result.FunctionBarHeight := FluentScaleY(42);
  Result.FunctionBarBottomPadding := FluentScaleY(8);
  Result.FunctionButtonHeight := FluentScaleY(30);
  Result.FunctionButtonRadius := FluentScaleY(6);
  Result.FunctionButtonHorizontalPadding := FluentScaleX(14);
  Result.FunctionButtonIconLabelGap := FluentScaleX(7);
  Result.FunctionKeyLabelWidth := FluentScaleX(14);
  Result.FunctionKeyLabelCaptionGap := FluentScaleX(7);
  Result.FunctionButtonGap := FluentScaleX(8);
  Result.PanelFooterHorizontalPadding := FluentScaleX(14);
  Result.StatusBarHeight := FluentScaleY(28);
  Result.StatusBarHorizontalPadding := FluentScaleX(14);
  Result.SearchFieldWidth := FluentScaleX(260);
  Result.SearchFieldHeight := FluentScaleY(32);
  Result.SearchFieldRadius := FluentScaleX(16);
  Result.SearchIconSize := FluentScaleX(12);
  Result.SearchIconLeftPadding := FluentScaleX(12);
  Result.SearchTextGap := FluentScaleX(8);
  Result.SearchTextRightPadding := FluentScaleX(12);
  Result.SearchEditHeight := FluentScaleY(24);
  Result.ThemeButtonWidth := FluentScaleX(30);
  Result.ThemeButtonHeight := FluentScaleY(26);
  Result.ThemeButtonRadius := FluentScaleX(6);
  Result.ThemeButtonGap := FluentScaleX(8);
  Result.BaseFontSize := 10;
  Result.SecondaryFontSize := 9;
end;
end.
