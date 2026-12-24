{ What the IDE of Arti Studio makes of the package. It is given the .dpk. }
program DesignTests;

{$APPTYPE CONSOLE}

uses
  SysUtils, Classes, Vcl.Forms, Ide.Components, Ide.Icons, Ide.Packages, Ide.Designer, ubarcodes,
  BarcodesReg;

var
  Failed: Integer;

procedure Check(const Name: string; Good: Boolean);
begin
  if Good then
    WriteLn('ok   ', Name)
  else
  begin
    WriteLn('FAIL ', Name);
    Inc(Failed);
  end;
end;

procedure TestPackage(const FileName: string);
var
  List: TPackageList;
  Item: TPackage;
begin
  List := TPackageList.Create;
  try
    Item := List.Add(FileName);
    Check('no error: ' + Item.Error, Item.Error = '');
    Check('nothing missing: ' + Item.Missing.CommaText, Item.Missing.Count = 0);
    Check('unit with Register: ' + Item.RegisterUnits.CommaText,
      SameText(Item.RegisterUnits.CommaText, 'BarcodesReg'));
    Check('pictures', Item.Icons.Count = 1);
    if Item.Icons.Count = 1 then
      LoadIcons(Item.Icons[0]);
  finally
    List.Free;
  end;
end;

procedure TestPalette;
var
  I, Count: Integer;
begin
  RegisterUnit('BarcodesReg', Register);
  Check('no errors: ' + RegisterErrors, RegisterErrors = '');
  Count := 0;
  for I := 0 to High(PaletteItems) do
    if PaletteItems[I].Page = 'Barcodes' then
    begin
      Inc(Count);
      if FindIcon(PaletteItems[I].ComponentClass.ClassName) = nil then
        Check('picture of ' + PaletteItems[I].ComponentClass.ClassName, False);
    end;
  Check('components: ' + IntToStr(Count), Count = 17);
  Check('unit of TBarcodeQR', UnitOfClass(TBarcodeQR) = 'ubarcodes');
end;

{ All barcodes on a form, and the form file read again }
procedure TestDesigner;
var
  Form: TForm;
  Designer: TFormDesigner;
  Problems: TStringList;
  I: Integer;
  Text: string;
begin
  Form := TForm.CreateNew(nil);
  Problems := TStringList.Create;
  try
    Form.SetBounds(0, 0, 900, 700);
    Designer := TFormDesigner.Create(Form);
    Designer.Parent := Form;
    Designer.SetBounds(0, 0, 900, 700);
    Designer.LoadText('object Form1: TForm1' + LineEnding + '  ClientHeight = 600' + LineEnding +
      '  ClientWidth = 800' + LineEnding + 'end' + LineEnding, Problems);
    Form.Show;
    for I := 0 to High(PaletteItems) do
      if PaletteItems[I].Page = 'Barcodes' then
        Designer.AddComponent(PaletteItems[I].ComponentClass, Designer.Form,
          Bounds(8, 8 + 30 * (I mod 17), 200, 100));
    Text := Designer.Text;
    Designer.LoadText(Text, Problems);
    Check('no problems: ' + Problems.Text, Problems.Count = 0);
    Check('the same form file', Designer.Text = Text);
  finally
    Problems.Free;
    Form.Free;
  end;
end;

begin
  Application.Initialize;
  TestPackage(ParamStr(1));
  TestPalette;
  TestDesigner;
  if Failed > 0 then
  begin
    WriteLn(Failed, ' failed');
    Halt(1);
  end;
  WriteLn('All tests of the package for the IDE passed');
end.
