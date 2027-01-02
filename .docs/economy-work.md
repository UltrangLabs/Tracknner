# Diseño de Economía Virtual y Progresión — Tracknner

Este documento define las reglas matemáticas, los flujos de monedas, el catálogo de precios, la curva de experiencia (XP) y los límites de seguridad de **Tracknner**. Su propósito es servir como fuente de verdad para el desarrollo del **Ticket #12 (`feat/economy-progression-rules-12`)** y los módulos posteriores de Misiones, Rachas, Tienda y Monetización.

---

## 1. Filosofía y Flujo Económico

En Tracknner, las **monedas virtuales** actúan como la moneda puente universal, mientras que la **comida (consumibles)** es el sumidero recurrente que transforma el esfuerzo físico en progreso de la mascota (XP).

```text
[Actividad Física + Misiones + Rachas + Ads/Premium]
                         │
                         ▼
                 MONEDAS VIRTUALES
                  │             │
                  ▼             ▼
         Comida (Consumible)   Cosméticos / Utilidad (Permanente)
                  │             │
                  ▼             ▼
           XP ──► Nivel        Guardarropa / Razas / Protección
                  │
                  ▼
          Evoluciones Visuales
```

### Principios de Diseño
1. **Unidad Ancla Clara:** $1\text{ día estándar de actividad}$ (15 minutos de carrera + misión básica) equivale a **$100\text{ monedas base}$**.
2. **Solo Números Enteros (`int`):** Todos los saldos, recompensas, precios y puntos de XP se manejan como enteros positivos para evitar errores de precisión decimal en base de datos local (SQLite) y sincronización.
3. **Decisión Estratégica:** El jugador siempre decide entre invertir sus monedas en **progresión inmediata** (comprar comida para subir de nivel) o **ahorrar** para personalización (cosméticos y nuevas razas).
4. **Salud sobre Farmeo:** Los topes diarios protegen tanto la economía de la app como la salud física del corredor, evitando incentivos para sobreentrenar o hacer trampa.

---

## 2. Fuentes de Ingreso (Faucets)

### 2.1. Recompensas Base
| Fuente | Fórmula / Regla | Ejemplo (15 min / MVP) | Límite de Seguridad |
| :--- | :--- | :---: | :--- |
| **Esfuerzo físico (Carrera)** | $2\text{ monedas / min activo}$ *(o $20\text{ monedas / km}$ con GPS en V2)* | $30\text{ monedas}$ | Máx. $60\text{ min/día}$ ($120\text{ monedas}$) |
| **Misión Diaria — Fácil** | Meta básica (ej. $15\text{ min}$ o $2\text{ km}$) | $70\text{ monedas}$ | $1\text{ misión / día}$ |
| **Misión Diaria — Media** | Meta intermedia (ej. $25\text{–}30\text{ min}$ o $4\text{ km}$) | $100\text{ monedas}$ | $1\text{ misión / día}$ |
| **Misión Diaria — Difícil** | Meta avanzada (ej. $40+\text{ min}$ o $6\text{ km}$) | $140\text{ monedas}$ | $1\text{ misión / día}$ |

> **Nota MVP (V1.0):** En la primera versión, completar la misión estática diaria de 15 minutos otorga un total consolidado de **$100\text{ monedas}$** ($30$ por tiempo + $70$ por misión).

### 2.2. Multiplicadores (Rachas y Monetización)
Para evitar la inflación exponencial al combinar bonificaciones, los multiplicadores se aplican de forma **aditiva** sobre la recompensa base y se redondean hacia abajo:

$$\text{Monedas Finales} = \lfloor \text{Monedas Base} \times (1 + B_{\text{racha}} + B_{\text{ad/premium}}) \rfloor$$

#### Bono por Racha de Días Consecutivos ($B_{\text{racha}}$)
| Días de Racha | Multiplicador Diario ($B_{\text{racha}}$) | Cofre de Hito (Pago único al alcanzar el día) |
| :--- | :---: | :---: |
| **Días 1 – 6** | $+0\%$ ($0.00$) | — |
| **Días 7 – 13** | $+10\%$ ($0.10$) | $+100\text{ monedas}$ (Día 7) |
| **Días 14 – 29** | $+20\%$ ($0.20$) | $+250\text{ monedas}$ (Día 14) |
| **Días 30+** | $+30\%$ ($0.30$, tope) | $+500\text{ monedas}$ (Día 30) |

#### Bono por Anuncio Recompensado o Suscripción Premium ($B_{\text{ad/premium}}$)
* **Valor:** $+50\%$ ($0.50$), aplicable **una sola vez por sesión completada**.
* **Usuarios Freemium:** Requiere ver un video publicitario completo (HU 4.2).
* **Usuarios Premium:** Se aplica automáticamente sin ver publicidad (HU 4.3).
* **Multiplicador máximo combinado:** $1 + 0.30 + 0.50 = 1.80\times$.

### 2.3. Techo Duro Diario (Hard Cap)
* **Tope diario por actividad + misión + multiplicadores:** **$350\text{ monedas/día}$**.
* **Excepciones al tope:** Los cofres de hito por racha (Día 7, 14, 30) y las compras In-App (IAP) **no** cuentan contra el techo diario.
* **Bono de Constancia Semanal (V2 — Saludable):** Para no penalizar a corredores que entrenan 3 veces por semana con días de descanso, completar al menos 3 sesiones en la misma semana otorga un bono fijo de **$+75\text{ monedas}$**.

---

## 3. Progresión de la Mascota (XP y Niveles)

### 3.1. Fórmula de Escalado de XP
Para evitar que los niveles altos se vuelvan inalcanzables (como ocurriría con $100 \times N$) y mantener un enganche inmediato desde el primer día, la experiencia requerida para pasar del nivel $N$ al nivel $N + 1$ se define como:

$$\text{XP}_{\text{req}}(N) = 100 + (N - 1) \times 50$$

La experiencia acumulada total necesaria para alcanzar un nivel $N$ desde Nivel 1 es:

$$\text{XP}_{\text{total}}(N) = \sum_{i=1}^{N-1} \left(100 + (i - 1) \times 50\right) = 25(N - 1)(N + 2)$$

### 3.2. Tabla de Progresión y Etapas Evolutivas
*Estimación de tiempo basada en un corredor promedio constante (4 sesiones/semana $\approx 300\text{ XP/semana}$).*

| Nivel ($N$) | XP para siguiente nivel | XP Acumulada Total | Tiempo Estimado | Hito / Evolución |
| :---: | :---: | :---: | :---: | :--- |
| **1** | $100$ | $0$ | Inicio | Etapa 1: Cachorro |
| **2** | $150$ | $100$ | Día 1 | Enganche inmediato en la primera sesión |
| **5** | $300$ | $700$ | ~2 semanas | **Etapa 2: Joven** (Primera evolución) |
| **10** | $550$ | $2,700$ | ~2 meses | Hito intermedio |
| **15** | $800$ | $5,950$ | ~4.5 meses | **Etapa 3: Adulto** (Segunda evolución) |
| **20** | $1,050$ | $10,450$ | ~8 meses | Hito avanzado |
| **30** | — *(Tope sugerido)* | $23,200$ | ~1.3 años | **Etapa 4: Legendario / Máximo** |

---

## 4. Catálogo de Precios (Sumideros / Sinks)

### 4.1. Consumibles (Conversión de Monedas a XP)
El bono de eficiencia por ahorrar para comida más cara se limita a un máximo de $+15\%$ para no distorsionar la curva de niveles.

| Ítem | Precio | XP Otorgada | Eficiencia | Equivalente en Esfuerzo |
| :--- | :---: | :---: | :---: | :--- |
| **Galleta básica** *(MVP)* | $25\text{ mon}$ | $+25\text{ XP}$ | $1.00\text{ XP/mon}$ | $0.25\text{ días}$ (4 clics por misión MVP) |
| **Croquetas** | $100\text{ mon}$ | $+105\text{ XP}$ | $1.05\text{ XP/mon}$ ($+5\%$) | $1\text{ día estándar}$ |
| **Filete energético** | $250\text{ mon}$ | $+275\text{ XP}$ | $1.10\text{ XP/mon}$ ($+10\%$) | $2.5\text{ días estándar}$ |
| **Banquete de campeón** | $500\text{ mon}$ | $+575\text{ XP}$ | $1.15\text{ XP/mon}$ ($+15\%$) | $5\text{ días estándar}$ |

### 4.2. Utilidad, Cosméticos y Desbloqueables
| Categoría | Ítem / Ejemplos | Precio | Esfuerzo Equivalente | Regla Especial |
| :--- | :--- | :---: | :---: | :--- |
| **Utilidad** | Protector de racha | $300\text{ mon}$ | $3\text{ días}$ | Máximo **2 en inventario** simultáneamente. |
| **Cosmético Común** | Collares, bandanas, lazos | $200\text{–}300\text{ mon}$ | $2\text{–}3\text{ días}$ | Compra rápida en la primera semana. |
| **Cosmético Raro** | Gafas, gorras, bufandas | $500\text{–}750\text{ mon}$ | $5\text{–}7\text{ días}$ | Meta semanal. |
| **Cosmético Épico** | Capas, tenis, disfraces | $1,200\text{–}1,800\text{ mon}$ | $12\text{–}18\text{ días}$ | Meta mensual aspiracional. |
| **Desbloqueable** | Nueva raza de mascota | $2,500\text{ mon}$ | $25\text{ días}$ | Inicia en Nivel 1 (renueva el sumidero de XP). |

### 4.3. Paquetes de Monedas (Compras In-App — HU 4.1)
| Paquete | Precio (USD) | Monedas | Relación ($\text{mon/\$}$) | Equivalente en Esfuerzo |
| :--- | :---: | :---: | :---: | :--- |
| **Básico** | $\$0.99$ | $300$ | $303\text{ mon/\$}$ | ~3 días estándar |
| **Popular** | $\$2.99$ | $1,000$ | $334\text{ mon/\$}$ ($+10\%$) | ~10 días estándar |
| **Mejor Valor** | $\$5.99$ | $2,500$ | $417\text{ mon/\$}$ ($+38\%$) | ~25 días estándar |

### 4.4. Tamaño Total del Sumidero Inicial (Catálogo Base V2)
* **Tienda permanente** (6 comunes + 6 raros + 4 épicos + 3 razas extra): $\approx 18,600\text{ monedas}$.
* **Subir 1 mascota del Nivel 1 al 30** ($23,200\text{ XP}$): entre $20,200$ y $23,200\text{ monedas}$.
* **Sumidero total inicial:** **$\approx 38,800\text{ a }41,800\text{ monedas}$**.

---

## 5. Integración de la Mascota Real (Modelo Separado + Sinergia de Manada)

Para promover la salud de las mascotas de carne y hueso sin desconectar al usuario de su mascota virtual ni romper el balance económico para quienes no tienen perro, se adopta el **Modelo Separado con Narrativa de Manada**:

1. **Roles Complementarios:**
   * **Mascota Real (Dominio de Actividad/Salud):** Almacena perfil real (nombre, raza, peso), kilómetros acumulados, historial de salidas en dúo y metas saludables. **No tiene XP ni niveles.**
   * **Mascota Virtual (Dominio de Economía/Gamificación):** Es el "Capitán de la Manada". Concentra la XP, niveles, evoluciones, comida y guardarropa, unificando el esfuerzo del usuario y de todas sus mascotas reales.
2. **Regla de Balance Económico:** Correr con la mascota real **no otorga un multiplicador infinito de monedas**. En su lugar:
   * Las misiones en *Modo Dúo* priorizan **tiempo activo y distancia suave** en lugar de velocidad ($\text{min/km}$).
   * Cumplir hitos en dúo (ej. 5, 25, 50 salidas juntos o cumplir la meta semanal saludable del perro) desbloquea **cosméticos exclusivos de vínculo** (bandanas, correas, medallas) para equipar en la mascota virtual.
3. **Puente Emocional (UX):** La mascota virtual actúa como la voz de las notificaciones y mensajes sobre el perro real (ej. *"¡Toby ya completó sus 10 km de la semana!"*).

---

## 6. Simulaciones de Balance (Escenarios a 30 Días)

Verificación del comportamiento económico con el tope de racha en $+30\%$ y techo duro diario de $350\text{ monedas}$:

| Perfil de Usuario (30 días) | Rutina | Ingreso Mensual | Progreso de Mascota (~65% en comida) | Compras en Tienda (~35% restante) |
| :--- | :--- | :---: | :--- | :--- |
| **1. Casual Gratis** | 3 días/sem (12 sesiones), 15 min, Misión Fácil. Sin racha larga ni ads. | **$1,200\text{ mon}$** *(+$300$ con bono semanal V2)* | **Nivel 5** *(Evolución 1 alcanzada)* | 1 cosmético común ($250$) + ahorro. |
| **2. Constante Gratis** | 30 días seguidos, 15 min, Misión Fácil. Racha perfecta + cofres. Sin ads. | **$4,290\text{ mon}$** | **Nivel 10** | 1 cosmético épico ($1,500$) o 1 raro + 1 común + protector. |
| **3. Constante + Ads/Premium** | 30 días seguidos, 25 min, Misión Media. Racha perfecta + cofres + $+50\%$ diario. | **$8,010\text{ mon}$** | **Nivel 13–14** *(cerca de Evolución 2)* | 1 raza nueva ($2,500$) + 1 común ($250$). |
| **4. Hardcore Premium (Mes 2)** | 30 días seguidos, racha en tope ($+30\%$), 60 min + Misión Difícil (topado a $350/\text{día}$). | **$10,500\text{ mon}$** | **Nivel 16–18** | 2–3 cosméticos épicos; el catálogo completo dura > 4 meses. |

---

## 7. Especificaciones Técnicas para el Ticket #12

Rama propuesta: `feat/economy-progression-rules-12`

### 7.1. Política de Dominio Centralizada (`EconomyRules` / `ProgressionPolicy`)
Evitar números mágicos dentro de los casos de uso. Centralizar las constantes en una clase/archivo de dominio:
* `baseXpRequirement = 100`
* `xpIncrementPerLevel = 50`
* `maxLevel = 30` *(configurable o sin tope si se define `null`)*
* `requiredExperienceForLevel(int level) => 100 + (level - 1) * 50`

### 7.2. Reglas de los Casos de Uso

#### 1. `AddCoins(amount)`
* **Validación:** Si `amount <= 0`, rechazar la operación con un error de dominio (ej. `InvalidAmountFailure`).
* **Acción:** Incrementar `balance = currentBalance + amount`.
* **Agnóstico:** No depende del origen de las monedas (carrera, misión, cofre o IAP).

#### 2. `DeductCoins(amount)`
* **Validación 1:** Si `amount <= 0`, rechazar con `InvalidAmountFailure`.
* **Validación 2:** Si `amount > currentBalance`, denegar la transacción devolviendo `InsufficientFundsFailure` **sin modificar el saldo**.
* **Acción:** Actualizar `balance = currentBalance - amount` (garantizando `balance >= 0`).

#### 3. `AddExperience(pet, xpAmount)`
* **Validación:** Si `xpAmount <= 0`, rechazar con `InvalidAmountFailure`.
* **Lógica de Subida Múltiple (Bucle `while`):**
  ```text
  currentXp = pet.experience + xpAmount
  currentLevel = pet.level

  while (currentLevel < maxLevel AND currentXp >= requiredExperienceForLevel(currentLevel)):
      currentXp = currentXp - requiredExperienceForLevel(currentLevel)
      currentLevel = currentLevel + 1

  // Si alcanzó el nivel máximo, limitar la XP remanente a 0 (o al tope definido)
  if (currentLevel == maxLevel):
      currentXp = 0
  ```
* **Resultado:** Retorna el nuevo estado de la mascota (`currentLevel`, `currentXp`) y una bandera o contador de cuántos niveles subió (`levelsGained`) para disparar las celebraciones y evoluciones en la capa de presentación (HU 3.3).

### 7.3. Casos de Prueba Unitarios Mínimos (DoD)
1. **Billetera — Suma válida:** Saldo `100` + `50` $\rightarrow$ `150`.
2. **Billetera — Montos inválidos:** `AddCoins(0)`, `AddCoins(-10)`, `DeductCoins(0)`, `DeductCoins(-5)` $\rightarrow$ fallan sin alterar saldo.
3. **Billetera — Deducción exacta:** Saldo `100` - `100` $\rightarrow$ `0` (permitido).
4. **Billetera — Fondos insuficientes:** Saldo `50` - `75` $\rightarrow$ falla (`InsufficientFundsFailure`) y saldo permanece en `50`.
5. **XP — Sin subir de nivel:** Nivel `1`, XP `20` + `50` $\rightarrow$ Nivel `1`, XP `70`.
6. **XP — Subida exacta:** Nivel `1`, XP `0` + `100` $\rightarrow$ Nivel `2`, XP `0`.
7. **XP — Subida con remanente:** Nivel `1`, XP `80` + `50` $\rightarrow$ Nivel `2`, XP `30`.
8. **XP — Subida múltiple en una sola llamada:** Nivel `1`, XP `0` + `300` $\rightarrow$ consume `100` (Nv 2) + `150` (Nv 3) $\rightarrow$ queda en **Nivel `3`, XP `50`**.
9. **XP — Tope de nivel máximo:** Al llegar a Nivel `30`, no supera el límite ni genera bucles infinitos.
### 7.4. Estado de Implementación (Ticket #12) ✅

| Especificación | Implementación |
| :--- | :--- |
| §7.1 Constantes | `kProgressionRules` en `lib/modules/pet/pet_core/domain/constants/progression_rules_values.dart` (`maxLevel = 30`, sin opción `null`). |
| §7.1 Fórmula | `requiredExperienceFor(level)` e `isMaxLevel(level)` en `pet_core/domain/services/progression_rules.dart` (funciones puras). |
| §7.2.1 `AddCoins` | `AddCoinsUseCase` + `WalletLocalDatasource.addCoins` (`lib/modules/profile/wallet/`). |
| §7.2.2 `DeductCoins` | `DeductCoinsUseCase` + `WalletLocalDatasource.deductCoins` (`lib/modules/profile/wallet/`). |
| §7.2.3 `AddExperience` | `AddExperienceUseCase` + `PetLocalDatasource.addExperience`, que aplica `applyExperience`. Devuelve `PetProgress = ({level, experience, levelsGained})` (`pet_core/domain/entities/pet_progress.dart`). |
| §7.3 Casos de prueba | Casos 1–4: `test/modules/profile/wallet/flows/wallet_coins_flow_test.dart`. Casos 5–9: `test/modules/pet/pet_core/domain/services/progression_rules_test.dart` (unitario) y `test/modules/pet/pet_core/flows/pet_experience_flow_test.dart` (con la base). |

**Errores:** el proyecto usa `CustomError` (`.agents/AGENTS.md`) en lugar de los nombres de este documento:

| Error del documento | `CustomError` | Detalle |
| :--- | :--- | :--- |
| `InvalidAmountFailure` | `badRequest` (400) | Error de validación en el campo `amount` (`UserAmountValidateSchema`). |
| `InsufficientFundsFailure` | `conflict` (409) | «Fondos insuficientes»; el saldo no cambia. |
| Usuario o mascota inexistente | `notFound` (404) | — |

**Decisiones tomadas al implementar:**
* **XP en el nivel máximo:** se ignora sin error (`levelsGained: 0`, XP en `0`), para no bloquear la compra de comida.
* **Mascotas creadas con la fórmula anterior** (`N × 100`): no se migran; el bucle las normaliza en su siguiente ganancia de XP. Mientras tanto, la barra del perfil se limita al 100 %.
* **Ubicación del cálculo:** funciones puras en `domain/services/`, aplicadas por el `LocalDatasource` (que simula el backend); un futuro `RemoteDatasource` delega el cálculo al servidor (ver `.docs/architecture/project-structure.md`, Nivel 2).
* **Fuera de este ticket:** las recompensas de la §2 (monedas por minuto, misiones, rachas, multiplicadores y techo diario) quedan para #16 y #18.
* **Pruebas en el dispositivo:** escenarios `pet-progression.*` en [`.docs/dev-tools/seed-scenarios.md`](dev-tools/seed-scenarios.md).
