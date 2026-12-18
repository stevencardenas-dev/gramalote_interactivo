-- Complemento exclusivo del volcado de noviembre. Una restauración conserva
-- los cambios que ya haya guardado el editor en Inicio.
SET NAMES utf8mb4;
START TRANSACTION;
SET @foto = 'pages/5c5f93fa-2a79-4266-b1ef-2255f8c12920-gallery.webp';
SET @aplicar = NOT EXISTS (SELECT 1 FROM site_settings WHERE setting_key = 'page:inicio')
  AND NOT EXISTS (SELECT 1 FROM schema_migrations WHERE name = 'debian-inicio-20261218');

INSERT INTO media (storage_disk, storage_path, public_url, mime_type, width_px,
                   height_px, source, checksum_sha256, crop_frames)
SELECT 'local', @foto, CONCAT('/media/', @foto), 'image/webp', 1152, 864, 'upload',
       '965b99c8e2b264a65f37d464d623b476671b4a1f575779503f21490ba695e985',
       '{"inicio-acceso":{"w":142.55,"l":-19.45,"t":-0.87}}'
WHERE @aplicar AND NOT EXISTS (
  SELECT 1 FROM media WHERE storage_disk = 'local' AND storage_path = @foto
);

INSERT INTO page_images (media_id)
SELECT id FROM media m WHERE @aplicar AND storage_disk = 'local' AND storage_path = @foto
  AND NOT EXISTS (SELECT 1 FROM page_images WHERE media_id = m.id);

INSERT INTO media (storage_disk, storage_path, public_url, mime_type, source, crop_frames)
SELECT 'public', f.url, f.url, 'image/jpeg', 'external', f.encuadre
FROM (
  SELECT '/img/home/exp-1.jpg' AS url, '{"inicio-experiencia-grande":{"w":101,"l":-0.5,"t":-14.62}}' AS encuadre
  UNION ALL SELECT '/img/home/exp-2b.jpg', '{"inicio-experiencia":{"w":126.7,"l":0.51,"t":-0.5}}'
  UNION ALL SELECT '/img/home/exp-3b.jpg', '{"inicio-experiencia":{"w":126.39,"l":-13.19,"t":-0.5}}'
) f WHERE @aplicar AND NOT EXISTS (SELECT 1 FROM media WHERE public_url = f.url);

INSERT INTO site_settings (setting_key, setting_value, description)
SELECT 'page:inicio', '{
  "quickAccess": [
    {
      "id": "que-hacer",
      "to": "/que-hacer",
      "label": "Qué hacer",
      "photo": "/img/home/que-hacer.jpg"
    },
    {
      "id": "comer",
      "to": "/donde-comer",
      "label": "Dónde comer",
      "photo": "/img/home/comer.jpg"
    },
    {
      "id": "dormir",
      "to": "/donde-dormir",
      "label": "Dónde dormir",
      "photo": "/img/home/dormir.jpg"
    },
    {
      "id": "historia",
      "to": "/historia",
      "label": "Su historia",
      "photo": "/media/pages/5c5f93fa-2a79-4266-b1ef-2255f8c12920-gallery.webp"
    },
    {
      "id": "comprar",
      "to": "/donde-comprar",
      "label": "Dónde comprar",
      "photo": "/img/home/comprar.jpg"
    }
  ]
}', 'Contenido editable de la página inicio'
WHERE @aplicar;

-- Evita volver a aplicar la foto si se restablece la página desde el panel.
INSERT INTO schema_migrations (name, checksum)
SELECT 'debian-inicio-20261218', @checksum_inicio
WHERE NOT EXISTS (SELECT 1 FROM schema_migrations WHERE name = 'debian-inicio-20261218');
COMMIT;
