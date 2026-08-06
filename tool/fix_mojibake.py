# Membalik kerusakan mojibake pada berkas sumber Dart.
# Berkas UTF-8 (tanpa BOM) sempat dibaca PowerShell 5.1 sebagai
# Windows-1252 lalu ditulis ulang sebagai UTF-8.
# Reversal: petakan tiap karakter mojibake kembali ke byte aslinya
# (cp1252 untuk pemetaan terdefinisi, identitas untuk kontrol C1),
# lalu decode sebagai UTF-8. Juga membersihkan BOM.
import pathlib
import sys

def reverse_mojibake(s: str) -> bytes:
    out = bytearray()
    for ch in s:
        o = ord(ch)
        if o < 0x80:
            out.append(o)
        elif 0x80 <= o <= 0x9F:
            out.append(o)  # kontrol C1: byte tak terdefinisi cp1252
        else:
            out.extend(ch.encode('cp1252'))
    return bytes(out)

roots = [pathlib.Path('lib/screens'), pathlib.Path('lib/widgets')]
failed = []
for root in roots:
    for p in sorted(root.glob('*.dart')):
        raw = p.read_bytes()
        text = raw.decode('utf-8-sig')  # sekalian buang BOM
        has_high = any(ord(c) > 0x7F for c in text)
        if not has_high:
            if raw.startswith(b'\xef\xbb\xbf'):
                p.write_bytes(text.encode('utf-8'))
                print(f'{p}: BOM dihapus (ascii bersih)')
            else:
                print(f'{p}: ascii, dilewati')
            continue
        try:
            fixed = reverse_mojibake(text).decode('utf-8')
        except (UnicodeEncodeError, UnicodeDecodeError) as e:
            failed.append(str(p))
            print(f'{p}: GAGAL dibalik otomatis: {e}')
            continue
        p.write_bytes(fixed.encode('utf-8'))  # UTF-8 tanpa BOM
        print(f'{p}: DIPERBAIKI')

if failed:
    print('\nFile yang perlu perbaikan manual:')
    for f in failed:
        print(' -', f)
    sys.exit(1)
print('\nSelesai.')
