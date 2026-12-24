{ Puts the barcodes in the palette of Arti Studio. Programs do not use this unit.

  This file is part of the package of LazBarcodes for Arti Studio, and has the same license.
  See LICENSE.txt. }
unit BarcodesReg;

interface

procedure Register;

implementation

{$R LazBarcodes.dcr}

uses
  Classes, ubarcodes;

procedure Register;
begin
  RegisterComponents('Barcodes', [TBarcodeQR, TBarcodeMicroQR, TBarcodeDataMatrix, TBarcodeAztec,
    TBarcodeAztecRune, TBarcodePDF417, TBarcodeMaxiCode, TBarcodeEAN, TBarcodeC128,
    TBarcode3of9, TBarcode2of5, TBarcodeC11, TBarcodeTelepen, TBarcodePlessey,
    TBarcodeChannelCode, TBarcodeMedical, TBarcodePostal]);
end;

end.
