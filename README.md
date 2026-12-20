# FPGA-Video-Pipeline
FPGA‑Video‑Pipeline to prosta, rzeczywista (real‑time) linia przetwarzania obrazu na FPGA, której celem jest detekcja obiektu na podstawie koloru oraz wyznaczenie i zaznaczenie jego środka ciężkości.

## Przegląd działania
Poniżej przedstawiono kolejne etapy przetwarzania obrazu:

### Wejście – obraz RGB 
Obraz wejściowy w przestrzeni barw RGB:

<img width="64" height="64" alt="out_sw_0" src="https://github.com/user-attachments/assets/0bb8e5ab-7458-456b-85ea-e9fd547f3333" />

### Konwersja do YCbCr 
Obraz zostaje przekształcony do przestrzeni barw YCbCr, co ułatwia segmentację koloru:

<img width="64" height="64" alt="out_sw_1" src="https://github.com/user-attachments/assets/57fba72f-bf44-491d-8758-53c4ee105132" />

### Binaryzacja – maska obiektu 
Na podstawie wybranego zakresu koloru tworzona jest binarna maska obszaru obiektu:

<img width="64" height="64" alt="out_sw_2" src="https://github.com/user-attachments/assets/16725c9f-bf0a-4354-8da3-2d6fb3794e0b" />

### Filtracja medianowa 
Maska jest wygładzana filtrem medianowym, aby usunąć szum i pojedyncze piksele:

<img width="64" height="64" alt="out_sw_3" src="https://github.com/user-attachments/assets/ba45599a-ab10-45ad-9d86-ff2a8348708e" />

### Wyznaczenie środka ciężkości 
Na przefiltrowanej masce obliczany jest środek ciężkości obiektu, który następnie jest zaznaczany na obrazie:

<img width="64" height="64" alt="out_sw_4" src="https://github.com/user-attachments/assets/516e15ca-7060-4616-b198-08dd40c0f9c7" />
