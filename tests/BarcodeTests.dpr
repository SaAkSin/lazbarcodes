{ Draws every kind of barcode, and compares some with patterns that a barcode reader has read.
  The bars are taken from the SVG file, so no screen is needed. }
program BarcodeTests;

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, TypInfo, MD5, Vcl.Graphics, Vcl.Forms, ubarcodes;

type
  TBarcodeClass = class of TLazBarcodeCustomText;

const
  Classes: array[0..16] of TBarcodeClass = (TBarcodeQR, TBarcodeMicroQR, TBarcodeDataMatrix,
    TBarcodeAztec, TBarcodeAztecRune, TBarcodePDF417, TBarcodeMaxiCode, TBarcodeEAN,
    TBarcodeC128, TBarcode3of9, TBarcode2of5, TBarcodeC11, TBarcodeTelepen, TBarcodePlessey,
    TBarcodeChannelCode, TBarcodeMedical, TBarcodePostal);

var
  Checks, Failed: Integer;

procedure Check(Good: Boolean; const Name: string);
begin
  Inc(Checks);
  if Good then Exit;
  Inc(Failed);
  WriteLn('FAILED ', Name);
end;

function Svg(Barcode: TLazBarcodeCustomBase): string;
var
  Stream: TStringStream;
begin
  Stream := TStringStream.Create('');
  try
    Barcode.SaveToSvgStream(Stream);
    Result := Stream.DataString;
  finally
    Stream.Free;
  end;
end;

{ The millimeters of a line of SVG as tenths of a pixel. A width of 1.5875 is 1.588 on one
  system and 1.587 on another. }
function InPixels(const Line: string): string;
var
  I, First: Integer;
  Invariant: TFormatSettings;
begin
  Invariant := DefaultFormatSettings;
  Invariant.DecimalSeparator := '.';
  Result := '';
  I := 1;
  while I <= Length(Line) do
  begin
    First := I;
    while (I <= Length(Line)) and (Line[I] in ['0'..'9', '.']) do
      Inc(I);
    if Pos('.', Copy(Line, First, I - First)) > 0 then
      Result := Result + IntToStr(Round(StrToFloat(Copy(Line, First, I - First),
        Invariant) * 960 / 25.4))
    else if I > First then
      Result := Result + Copy(Line, First, I - First)
    else
    begin
      Result := Result + Line[I];
      Inc(I);
    end;
  end;
end;

{ The shapes without the texts, whose font may change }
function Pattern(Barcode: TLazBarcodeCustomBase): string;
var
  Lines: TStringList;
  I: Integer;
  Shapes: string;
begin
  Lines := TStringList.Create;
  try
    Lines.Text := Svg(Barcode);
    Shapes := '';
    for I := 0 to Lines.Count - 1 do
      if (Pos('    <rect', Lines[I]) = 1) or (Pos('    <polygon', Lines[I]) = 1) or
        (Pos('    <circle', Lines[I]) = 1) then
        Shapes := Shapes + InPixels(Lines[I]) + #10;
    Result := MD5Print(MD5String(Shapes));
  finally
    Lines.Free;
  end;
end;

procedure TestAllKinds;
var
  I, Kind, First, Last: Integer;
  Barcode: TLazBarcodeCustomText;
  Info: PPropInfo;
  Name, Text: string;
  Stream: TMemoryStream;
begin
  for I := 0 to High(Classes) do
  begin
    Barcode := Classes[I].Create(nil);
    Stream := TMemoryStream.Create;
    try
      Info := GetPropInfo(Barcode, 'BarcodeType');
      First := 0;
      Last := 0;
      if Info <> nil then
      begin
        First := GetTypeData(Info^.PropType)^.MinValue;
        Last := GetTypeData(Info^.PropType)^.MaxValue;
      end;
      for Kind := First to Last do
      begin
        Name := Barcode.ClassName;
        if Info <> nil then
        begin
          SetOrdProp(Barcode, Info, Kind);
          Name := Name + ' ' + GetEnumName(TypeInfo(TBarcodeType), Kind);
        end;
        Barcode.SampleText;
        Text := Svg(Barcode);
        Check(Barcode.ErrorString = '', Name + ': ' + Barcode.ErrorString);
        Check((Pos('    <rect', Text) > 0) or (Pos('    <polygon', Text) > 0), Name + ' has bars');
        Stream.Clear;
        Barcode.SaveToEpsStream(Stream);
        Check(Stream.Size > 500, Name + ' as EPS');
      end;
    finally
      Stream.Free;
      Barcode.Free;
    end;
  end;
end;

procedure TestPattern(BarcodeClass: TBarcodeClass; const Text, Expected: string);
var
  Barcode: TLazBarcodeCustomText;
  Found: string;
begin
  Barcode := BarcodeClass.Create(nil);
  try
    Barcode.Text := Text;
    Found := Pattern(Barcode);
    Check(Found = Expected, Barcode.ClassName + ' ' + Text + ': ' + Found);
  finally
    Barcode.Free;
  end;
end;

procedure TestSvg;
var
  Barcode: TBarcodeC128;
begin
  Barcode := TBarcodeC128.Create(nil);
  try
    Barcode.Text := 'a<b&c';
    Check(Pos('>a&lt;b&amp;c</text>', Svg(Barcode)) > 0, 'text in SVG');
    Barcode.ForegroundColor := clRed;
    Check(Pos('fill="#FF0000">a&lt;', Svg(Barcode)) > 0, 'the text has the color of the bars');
    Barcode.Font.Color := clBlue;
    Check(Pos('fill="#0000FF">a&lt;', Svg(Barcode)) > 0, 'or its own');
  finally
    Barcode.Free;
  end;
end;

procedure TestErrors;
var
  Barcode: TBarcodeEAN;
begin
  Barcode := TBarcodeEAN.Create(nil);
  try
    Barcode.Text := 'letters';
    Check(Barcode.ErrorString <> '', 'letters in EAN');
    Barcode.Text := '978123456789';
    Check(Barcode.ErrorString = '', 'digits in EAN');
  finally
    Barcode.Free;
  end;
end;

{ What a form file keeps }
procedure TestStreaming;
var
  Barcode, Copied: TBarcode2of5;
  Stream: TMemoryStream;
begin
  Barcode := TBarcode2of5.Create(nil);
  Copied := TBarcode2of5.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Barcode.BarcodeType := bctITF14;
    Barcode.Text := '1234567890123';
    Barcode.AutoSize := True;
    Stream.WriteComponent(Barcode);
    Stream.Position := 0;
    Stream.ReadComponent(Copied);
    Check(Copied.RecommendedSymbolSize, 'RecommendedSymbolSize stays');
    Check(Copied.Text = '1234567890123', 'Text');
    Check((Copied.Width = Barcode.Width) and (Copied.Height = Barcode.Height), 'the size');
    Check(Pattern(Copied) = Pattern(Barcode), 'the bars');
  finally
    Stream.Free;
    Copied.Free;
    Barcode.Free;
  end;
end;

begin
  Application.Initialize;
  TestAllKinds;
  TestPattern(TBarcodeQR, '안녕하세요 <Arti>',
    '1f0a1c7cb0fcf8a19732fc25956c7301');
  TestPattern(TBarcodeDataMatrix, 'Hello (Arti)',
    '6bc58b4040e8ea7bd4381e5c6eee9338');
  TestPattern(TBarcodeAztec, 'Hello (Arti)',
    '4406a75da980d7b00b2f15ffed62499f');
  TestPattern(TBarcodePDF417, 'Hello (Arti)',
    'a2e47d0234787b3e07e9fecece58b76e');
  TestPattern(TBarcodeMaxiCode, 'Hello (Arti)',
    'eee8378ea73cf22e217b09a77a742ea9');
  TestPattern(TBarcodeEAN, '978123456789',
    'd0498e4c4a9c8345bc90539d8fedd0a3');
  TestPattern(TBarcodeC128, 'Sample-Code-128',
    'a6e9b47d0027689eaa579d5bf86ad631');
  TestSvg;
  TestErrors;
  TestStreaming;
  WriteLn(Checks, ' checks, ', Failed, ' failed');
  if Failed > 0 then
    Halt(1);
end.
