-- Dados migrados do site antigo: time S3DEX e o elenco (fotos ficam em /fotos no próprio site)
insert into public.docs (collection, id, data, created_at) values
  ('teams', 's3dex-j2pe', '{"color": "#d0f02d", "createdAt": 1796351344350, "name": "S3DEX", "tag": "SDX", "updatedAt": 1796351344350}'::jsonb, to_timestamp(1796351344350/1000.0)),
  ('players', 'fdns-shli', '{"createdAt": 1796351314837, "name": "Fernando Saraiva", "nick": "FDNS", "teamId": "s3dex-j2pe", "updatedAt": 1796351352514, "photoId": "fotos/fdns.webp"}'::jsonb, to_timestamp(1796351314837/1000.0)),
  ('players', 'rogue-d10g', '{"nick": "rogue", "name": "Diogo", "teamId": "s3dex-j2pe", "createdAt": 1796398100000, "updatedAt": 1796398100000, "photoId": "fotos/rogue.webp"}'::jsonb, to_timestamp(1796398100000/1000.0)),
  ('players', 'capitain2467-b7s2', '{"nick": "capitain2467", "name": "Bruno Sessin", "teamId": "s3dex-j2pe", "createdAt": 1796398400000, "updatedAt": 1796398400000, "photoId": "fotos/capitain2467.webp"}'::jsonb, to_timestamp(1796398400000/1000.0)),
  ('players', 'blunk-r4m1', '{"nick": "blunk", "name": "Rafael Marinho", "teamId": "s3dex-j2pe", "createdAt": 1796398700000, "updatedAt": 1796398700000, "photoId": "fotos/blunk.webp"}'::jsonb, to_timestamp(1796398700000/1000.0)),
  ('players', 'adalto-j9q4', '{"nick": "adalto", "name": "João Pedro Quintanilha", "teamId": "s3dex-j2pe", "createdAt": 1796398900000, "updatedAt": 1796398900000, "photoId": "fotos/adalto.webp"}'::jsonb, to_timestamp(1796398900000/1000.0)),
  ('players', 'dubleg-g8r3', '{"nick": "dubleG", "name": "Gustavo Guerra", "teamId": "s3dex-j2pe", "createdAt": 1796399100000, "updatedAt": 1796399100000, "photoId": "fotos/dubleg.webp"}'::jsonb, to_timestamp(1796399100000/1000.0)),
  ('players', 'coco-n5e7', '{"nick": "coco", "name": "Nicolas Eduardo", "teamId": "s3dex-j2pe", "createdAt": 1796399300000, "updatedAt": 1796399300000, "photoId": "fotos/coco.webp"}'::jsonb, to_timestamp(1796399300000/1000.0))
on conflict (collection, id) do update set data = excluded.data;
