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
        Shapes := Shapes + Lines[I] + #10;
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
    'b90d4248766f42f926f68e941f28674a');
  TestPattern(TBarcodeDataMatrix, 'Hello (Arti)',
    '8891ab9ea1f222449e5458d9a5b74bc4');
  TestPattern(TBarcodeAztec, 'Hello (Arti)',
    'a0cf2d3d2f995951fa086109c98b5c97');
  TestPattern(TBarcodePDF417, 'Hello (Arti)',
    'e35b6089493ef6255b593a5251b5a537');
  TestPattern(TBarcodeMaxiCode, 'Hello (Arti)',
    'd52a978c0756b219daf8ef656bd42913');
  TestPattern(TBarcodeEAN, '978123456789',
    '031cf09905c9eec672cae98cfd62394f');
  TestPattern(TBarcodeC128, 'Sample-Code-128',
    '6ab0dec8955f6fe3c132f58dc37a67ae');
  TestSvg;
  TestErrors;
  TestStreaming;
  WriteLn(Checks, ' checks, ', Failed, ' failed');
  if Failed > 0 then
    Halt(1);
end.
