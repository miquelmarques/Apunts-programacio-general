# AWS Lambda Security

Laboratori d'AWS SimuLearn: una funció Lambda dins d'una VPC privada que llegeix les credencials de Secrets Manager, consulta una base de dades RDS MySQL i desa el resultat a S3.

![Arquitectura](img/arquitectura-lambda-security.png)

## Què hem de fer

1. Connectar la Lambda a la VPC (subxarxes privades + security group amb accés a l'RDS pel 3306).
2. Afegir la **variable d'entorn** `secret_arn` amb l'ARN del secret de Secrets Manager (*Configuration → Environment variables*). El codi la llegeix amb `os.environ['secret_arn']`.
3. Crear un **gateway VPC endpoint** per a S3 (`com.amazonaws.us-east-1.s3`, tipus Gateway) associat a les taules de rutes de les subxarxes privades.
4. Descomentar els blocs de prova de RDS i S3 a `lambda_function.py` i posar-hi el nom del bucket.
5. Executar el test dues vegades: la primera crea i omple la taula `talentpool`, la segona fa la consulta i puja `results.json` a S3.

**Repte DIY:** canviar la consulta a `WHERE occupation LIKE 'Data Scientist'` i pujar el resultat al bucket DIY.

![Gateway endpoint](img/s3-gateway-endpoint.png)

## Fitxers

| Fitxer | Descripció |
|---|---|
| [`lambda-security.html`](lambda-security.html) | Explicació completa amb el codi i els passos (obre'l al navegador) |
| [`codi/lambda_function.py`](codi/lambda_function.py) | Handler de la Lambda |
| [`codi/db.py`](codi/db.py) | Classe `DB` per fer consultes amb `pymysql` |
| [`codi/data.csv`](codi/data.csv) | 5.000 registres de prova per a la taula `talentpool` |
