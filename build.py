# Empacota src/ em HDMI-Direto-<versão>.zip com finais de linha LF
import os, re, zipfile
aqui = os.path.dirname(os.path.abspath(__file__))
src = os.path.join(aqui, 'src')
ver = re.search(r'^version=(.+)$', open(os.path.join(src, 'module.prop'), encoding='utf-8').read(), re.M).group(1).strip()
saida = os.path.join(aqui, f'HDMI-Direto-{ver}.zip')
with zipfile.ZipFile(saida, 'w', zipfile.ZIP_DEFLATED) as z:
    for raiz, _, arqs in os.walk(src):
        for a in sorted(arqs):
            p = os.path.join(raiz, a)
            info = zipfile.ZipInfo(os.path.relpath(p, src).replace(os.sep, '/'))
            info.external_attr = (0o755 if a.endswith('.sh') or a == 'update-binary' else 0o644) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, open(p, 'rb').read().replace(b'\r\n', b'\n'))
print(saida)
