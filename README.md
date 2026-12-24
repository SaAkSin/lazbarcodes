# LazBarcodes
> 아띠 스튜디오 패키지로 만든 LazBarcodes. QR 코드와 바코드 50여 종을 그리는 컴포넌트입니다

폼에 놓고 `Text`에 내용을 적으면 바코드가 나옵니다. 그림 파일(BMP, PNG), SVG, EPS로 저장할 수도 있습니다.

소스는 [LazBarcodes 2.0.2](https://wiki.freepascal.org/LazBarcodes)에서 가져와 아띠 스튜디오의 VCL에 맞게 고쳤습니다. 원본 프로젝트가 만든 공식 패키지는 아닙니다. 바꾼 것은 [원본과 다른 점](#원본과-다른-점)에 있습니다.

## 설치

아띠 스튜디오의 **Component > Install Packages**에서 **Add from GitHub...**를 누르고 `saaksin/lazbarcodes`를 더합니다. 팔레트에 **Barcodes** 쪽이 생깁니다.

폼에 놓지 않고 코드에서만 쓰려면 **Project > Manage Packages...**나 터미널에서 설치합니다.

```sh
arti add saaksin/lazbarcodes
```

## 사용 예

```pascal
uses
  Vcl.Imaging.pngimage, ubarcodes;

procedure TForm1.Button1Click(Sender: TObject);
begin
  BarcodeQR1.Text := 'https://example.com/주문/1024';
  BarcodeQR1.ECCLevel := eBarcodeQR_ECCLevel_M;
  if BarcodeQR1.ErrorString <> '' then
    ShowMessage(BarcodeQR1.ErrorString)
  else
    BarcodeQR1.SaveToFile('/tmp/order.png', TPngImage);
end;
```

| 컴포넌트 | 바코드 |
| --- | --- |
| `TBarcodeQR`, `TBarcodeMicroQR` | QR 코드, 마이크로 QR |
| `TBarcodeDataMatrix`, `TBarcodeAztec`, `TBarcodeAztecRune`, `TBarcodeMaxiCode` | Data Matrix, Aztec, MaxiCode |
| `TBarcodePDF417` | PDF417, MicroPDF417 |
| `TBarcodeEAN` | EAN-8, EAN-13, ISBN, UPC-A, UPC-E, EAN-14, NVE-18 |
| `TBarcodeC128`, `TBarcode3of9`, `TBarcode2of5`, `TBarcodeC11` | Code 128, GS1-128, Code 39, Code 93, ITF-14, Code 11 |
| `TBarcodePostal` | 한국 우편, 일본, 독일, 미국 등의 우편 바코드 |
| `TBarcodeMedical`, `TBarcodePlessey`, `TBarcodeTelepen`, `TBarcodeChannelCode` | Codabar, PZN, MSI 등 |

- 종류는 `BarcodeType`으로 고릅니다.
- EAN-13은 검사 숫자를 뺀 12자리, EAN-8은 7자리를 적습니다. 검사 숫자는 컴포넌트가 붙입니다. ISBN(`bctISBN`)은 13자리를 그대로 적습니다.
- 크기는 바코드 종류가 권하는 대로 정해집니다. `Scale`이나 `SymbolHeight`를 바꾸면 `RecommendedSymbolSize`가 꺼지고 그 값을 씁니다. `Scale`이 `0`이면 컨트롤의 크기에 맞춥니다.
- 맞지 않는 글자를 적으면 바코드 대신 오류가 나오고, `ErrorString`에 이유가 있습니다.

## 원본과 다른 점

- LCL 대신 아띠 스튜디오의 VCL을 씁니다. VCL에 없는 드래그, 도킹 이벤트와 `BorderSpacing`은 뺐습니다.
- 화면에 그림을 거치지 않고 바로 그려서 Retina 화면에서도 선명합니다.
- 글자색을 정하지 않으면 바코드의 색을 따릅니다. 어두운 모드에서 흰 바탕에 흰 글자가 되는 것을 막습니다.
- SVG와 EPS: MaxiCode가 보이지 않거나 뒤집히던 것, `<`나 `&`, 괄호가 있는 글이 파일을 깨뜨리던 것을 고쳤습니다.
- 폼 파일에서 크기를 읽을 때 `RecommendedSymbolSize`가 꺼지던 것을 고쳤습니다.
- 처음 놓은 바코드를 크기를 바꾸기 전에 저장하면 프로그램이 멈추던 것을 고쳤습니다.

모두 `scripts/arti.patch`에 있습니다.

## 버전

버전은 원본과 같습니다. 이 패키지에서만 고친 것이 있으면 마지막 자리를 올립니다. 원본의 새 버전을 가져올 때는 이렇게 합니다.

```sh
scripts/update.sh 2.0.2
git diff
tests/run.sh
```

## 시험

Free Pascal 3.2.4와 아띠 스튜디오의 소스가 필요합니다. 옆 폴더에 없으면 `ARTI_STUDIO`에 위치를 적습니다. 모든 종류를 그려 보고, QR 코드 등 7가지는 바코드 판독 프로그램(ZXing)이 읽은 무늬와 비교합니다. 화면 없이 리눅스에서도 됩니다.

```sh
tests/run.sh
```

## 라이선스

[BSD 3-Clause](LICENSE.txt)입니다. 앱에 넣어 배포할 때는 저작권 표시와 라이선스 글을 앱의 정보나 문서에 넣어야 합니다.

바코드를 만드는 `src/zint`는 [Zint](https://zint.org.uk)의 엔진을 파스칼로 옮긴 것입니다. LazBarcodes는 José Mejuto와 Werner Pamler가 만들었습니다.
