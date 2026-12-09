# Impacto Web3 — fundraising con propósito

Proyecto académico funcional en código fuente para Ethereum Sepolia. Una interfaz responsive, cinco campañas de ejemplo, cinco contratos conectados, un backend de lectura y una colección NFT. Los proyectos iniciales son ficticios; no representan organizaciones reales ni recaudación real. COCO es un crédito de prueba sin canje ni valor prometido.

## 1. Problema y justificación

Las donaciones suelen depender de plataformas que controlan el historial, deciden cuándo entregar fondos y emiten reconocimientos que no pueden verificarse independientemente. Impacto registra los aportes, la meta, la custodia, los reembolsos y las insignias en Ethereum. Una persona puede consultar el historial y la pertenencia de sus NFTs mediante la wallet y verificar las transacciones en Etherscan.

Blockchain no certifica que un proyecto exista ni que se ejecute realmente. Los informes posteriores son evidencias declaradas por beneficiarios y revisadas por un rol independiente. IPFS permite identificar el contenido por CID, pero necesita pinning para disponibilidad. Nunca subas información privada o confidencial.

## 2. Arquitectura

```text
MetaMask ────── firma ────── Fundraising (AccessControl)
    │                             │             │
    ├─ compra ── CoCoin ERC20      │             └─ DonationBadge ERC721
    └─ approve ─ CampaignVault ◄──┘                  (soulbound)
                      │
                      └── CoCoin: custody / release / refund

Beneficiario ── ImpactReports ── consulta Fundraising
Revisor ─────── ImpactReports (AccessControl)
Frontend Vite ── /api/data ── ethers JsonRpcProvider ── contratos
Metadatos NFT / evidencias ── HTTPS o Pinata/IPFS
```

| Contrato | Base de clase | Adaptación |
|---|---|---|
| CoCoin | CoCoin | ERC-20, compra a tasa fija; se eliminó la venta y mint administrativo sin respaldo. Solo crédito de prueba. |
| DonationBadge | NFTClase | ERC-721 con URI, autorización de emisión exclusiva al contrato de campañas, niveles acumulativos y no transferibles. |
| CampaignVault | Lock, multiSignWallet, SimpleCoin | Custodia por campaña en ERC-20; solo Fundraising puede liberar o reembolsar conforme al estado. No es multisig y no contiene atajos administrativos de retiro. |
| Fundraising | NFTSale | Campañas, metas, roles, fechas, aportes múltiples, recompensas por niveles, cierre y cancelación. |
| ImpactReports | DocumentFlow | Registro de hash, URI, autor y fecha, revisión por rol separado, rechazo con motivo y bloqueo de autoaprobación. |

Se usan Solidity 0.8.28, OpenZeppelin 5.2, Hardhat 2, ethers 6, JavaScript/Vite y Express. No hay base de datos requerida. La fuente de verdad son los contratos. `shared/deployment.json` contiene únicamente direcciones, ABI y argumentos públicos.

## 3. Proyectos de demostración

| Campaña | Meta COCO | Semilla | Impulso | Legado |
|---|---:|---:|---:|---:|
| Agua para todos | 10,000 | 100 | 500 | 1,500 |
| Aulas del futuro | 15,000 | 100 | 600 | 2,000 |
| Bosque vivo | 12,000 | 100 | 500 | 1,500 |
| Huellas de esperanza | 8,000 | 100 | 400 | 1,200 |
| Salud sin fronteras | 20,000 | 100 | 800 | 2,500 |

Se inicializan al desplegar con duración de 30 días. Los montos, temáticas, nombres y plazos son decisiones de demostración. Se pueden añadir proyectos por la interfaz de administración; los nuevos usan diseños genéricos de insignia (el proyecto y tier exactos están registrados on-chain). Por defecto, el deployer es beneficiario de las cinco campañas; para una demostración con separación de roles usa `BENEFICIARIES` con cinco direcciones. Si el deployer es beneficiario, concede el rol de revisión a otra wallet para que revise sus evidencias.

## 4. Reglas de negocio

- 1 ETH de prueba produce 100,000 COCO. No existe venta de COCO por ETH, mint arbitrario ni recuperación del ETH enviado a CoCoin; compra únicamente montos de testnet necesarios.
- Donar requiere saldo y autorización ERC-20 al **CampaignVault**, no a Fundraising. La interfaz solicita autorización y donación por separado, solo cuando hace falta.
- Cada tier se desbloquea por donación acumulada por proyecto. Un donante que alcanza Legado obtiene las tres insignias, una por nivel. El NFT se emite inmediatamente, pero es revocado si se obtiene reembolso de esa campaña.
- Se puede finalizar la campaña cuando alcanza su meta o vence el plazo. Cualquier cuenta puede ejecutar el cierre; si se alcanza meta los COCO van al beneficiario inmutable; si no, los donantes pueden recuperar sus COCO individualmente. Mientras nadie finalice, no hay liberación automática. Los aportes históricos y el conteo de donantes se conservan en el proyecto incluso después de reembolsos; no representan el saldo actual de custodia.
- Un gestor puede cancelar una campaña activa que no ha alcanzado meta; no puede tomar el dinero de la custodia. Las campañas cerradas no aceptan aportes.
- El rol DEFAULT_ADMIN_ROLE concede/revoca permisos; MANAGER_ROLE crea/cancela proyectos; REVIEWER_ROLE revisa evidencias. El beneficiario de campaña exitosa puede registrar evidencias, pero no aprobar las propias.
- El frontend oculta acciones administrativas, pero el contrato impone realmente las autorizaciones. El backend es de solo lectura y no almacena claves de wallets.

## 5. Ejecutar en Windows / VS Code

Instala Node.js 22 LTS, Git (opcional) y MetaMask. Abre la carpeta del proyecto en VS Code. En PowerShell:

```powershell
npm install
Copy-Item .env.example .env
npm run compile
npm test
npm run coverage
```

La instalación y compilación requieren acceso a npm y al repositorio de compiladores Solidity. Se incluyen 34 casos Hardhat (éxito, revert, permisos, aislamiento de custodia, reembolsos, NFT, revisión). El objetivo es ≥80% de cobertura de líneas; comprueba el resultado real de `npm run coverage` y abre `coverage/index.html`. No se ha medido en el entorno de entrega; no se afirma que se alcanzó el porcentaje.

### Red local (sin ETH Sepolia)

En cuatro terminales de VS Code, en la misma carpeta:

```powershell
# terminal 1 — déjala abierta
npm run node
# terminal 2 — ejecuta y termina
npm run deploy:local
# terminal 3 — déjala abierta
npm run api
# terminal 4 — déjala abierta
npm run dev
```

Abre http://localhost:5173. En MetaMask agrega red Hardhat (RPC `http://127.0.0.1:8545`, ID 31337, ETH). Importa una de las cuentas que imprime `hardhat node` para pruebas, en una wallet separada: son claves públicas de desarrollo, nunca las uses para fondos reales. Primera cuenta = administrador. Otra cuenta = donante. Si reinicias el nodo debes volver a desplegar y reiniciar el frontend/backend para cargar el nuevo JSON.

## 6. Desplegar en Sepolia

1. Crea una wallet de pruebas independiente, consigue ETH Sepolia de un faucet y una URL RPC (Alchemy, Infura u otro). Obtén una API key Etherscan. Configura `.env`: `SEPOLIA_RPC_URL`, `DEPLOYER_PRIVATE_KEY` (con `0x`), `ETHERSCAN_API_KEY`, y `BADGE_METADATA_BASE` (ver siguiente sección). No compartas ni subas `.env`.
2. Si usarás varios beneficiarios, escribe `BENEFICIARIES=0x...,0x...,0x...,0x...,0x...` con direcciones reales de prueba.
3. Corre:

```powershell
npm run compile
npm run deploy:sepolia
npm run verify:sepolia
```

El despliegue imprime direcciones de los cinco contratos, vincula los managers una sola vez y registra las cinco campañas. Guarda `shared/deployment.json` antes de volver a desplegar: contiene las direcciones actuales. La verificación usa el plugin Hardhat/Etherscan con los argumentos originales. Revisa cada contrato en https://sepolia.etherscan.io y confirma que el código fuente aparece verificado. Si una transacción falla parcialmente, revisa los contratos impresos; un nuevo despliegue crea un conjunto diferente, no reutiliza contratos anteriores.

## 7. Metadatos NFT y Pinata

### Opción A: Pinata (recomendada)

Hay 18 SVG originales: 15 específicos de las cinco campañas y 3 genéricos. Crea un token Pinata con permiso de pinning, guárdalo únicamente en `.env` como `PINATA_JWT` y ejecuta antes de desplegar contratos:

```powershell
node scripts/metadata.cjs --pinata
```

El script intenta subir una carpeta de imágenes, después una carpeta de JSON cuyos `image` apuntan a los CID de imágenes. Copia la línea que imprime `BADGE_METADATA_BASE=ipfs://.../` a `.env`. Antes de desplegar comprueba que `ipfs://CID/0-1.json` y el `image` correspondiente se abren en tu gateway. Si la API de Pinata cambia o anida carpetas, usa los pasos manuales siguientes.

Manualmente: sube todos los SVG de `public/badges/` en una carpeta Pinata y obtén su CID. Edita los 18 JSON para que `image` sea `ipfs://CID_IMAGENES/0-1.svg` (con su nombre correspondiente); sube solo los JSON a una carpeta distinta. Configura la base `ipfs://CID_JSON/` con barra final, verificando las rutas. Los contratos no permiten modificar la base después del despliegue.


### Evidencias

En una campaña exitosa, el beneficiario sube voluntariamente un archivo público a Pinata desde su dashboard. Copia la URI del archivo y en el detalle de campaña selecciona el mismo archivo local. El navegador calcula su keccak256, registra hash y URI; el revisor contrasta el contenido y aprueba/rechaza. El contrato no verifica automáticamente que URI y hash correspondan. La interfaz muestra las últimas 30 evidencias públicas globales filtradas por proyecto y las últimas 50 en administración.

## 8. Publicar en Vercel

1. Antes de publicar, ejecuta el despliegue Sepolia y confirma `shared/deployment.json` con `chainId:11155111` y las cinco direcciones. No publiques un JSON del nodo local.
2. Sube esta carpeta a un repositorio (sin `.env`, `node_modules`, artefactos ni claves). Importa el repositorio en Vercel. Framework Vite, comando `npm run build`, salida `dist`. La función serverless `api/data.js` se despliega con el sitio.
3. En Environment Variables de Vercel agrega `SEPOLIA_RPC_URL` sin prefijo VITE_. No necesitas poner claves privadas, API Etherscan ni JWT de Pinata en Vercel. El backend solo lee. Despliega y verifica `/api/data?kind=projects`.
4. Abre la URL HTTPS en el navegador integrado de MetaMask móvil, habilita redes de prueba y elige Sepolia. Conecta la wallet, compra COCO y realiza una donación. El diseño se adapta a celular. No se usa WalletConnect; requiere proveedor inyectado de MetaMask.

Alternativa: ejecutar `npm run api` como servicio Express en Railway con el mismo JSON y RPC, `PORT` asignado por Railway; si eliges esta alternativa configura un proxy HTTPS `/api/data` de Vercel hacia el backend Railway. La ruta integrada de Vercel ya está lista sin Railway.

## 9. Demo sugerida para exponer

1. Abrir catálogo, ver cinco proyectos y metas.
2. Conectar cuenta normal, verificar que no aparece administración.
3. Comprar 1,000 COCO de prueba con 0.01 ETH Sepolia (más gas), o monto menor para la demo.
4. Donar 100 COCO a Agua para todos: desbloquear Semilla. Donar otros 400: Impulso. Consultar Mi perfil y actividad, abrir transacción en Etherscan.
5. Cambiar a cuenta administradora y crear campaña con meta pequeña (p.ej. 100 COCO, tiers 10/30/50). Donar con cuenta normal y finalizar al llegar a la meta.
6. Con beneficiario, publicar evidencia; con un revisor independiente, aprobarla. En una segunda campaña, cancelar y solicitar reembolso desde cuenta donante; mostrar revocación del NFT.
7. Mostrar terminal `npm test`, reporte `npm run coverage` y contratos verificados en Etherscan.


Referencias de configuración: https://v2.hardhat.org/hardhat-runner/plugins/nomicfoundation-hardhat-verify 

