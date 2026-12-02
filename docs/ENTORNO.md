# Entorno de desarrollo

Versiones con las que se compila y prueba el proyecto. Si algo falla al
instalar, comparar contra esta tabla antes de tocar código.

## Versiones

| Componente | Versión | Dónde se define / verifica |
|---|---|---|
| Flutter | **3.41.7** (stable) | `flutter --version` |
| Dart | **3.11.5** | `dart --version` · `pubspec.yaml` (`sdk: ^3.11.5`) |
| Java (JDK) | **17** · OpenJDK 17.0.19 | `java -version` · `android/app/build.gradle.kts` |
| Gradle | **8.14** | `android/gradle/wrapper/gradle-wrapper.properties` |
| Android Gradle Plugin | **8.11.1** | `android/settings.gradle.kts` |
| Kotlin | **2.2.20** | `android/settings.gradle.kts` |
| compileSdk | **36** | valor por defecto de Flutter (`flutter.compileSdkVersion`) |
| minSdk | **24** | valor por defecto de Flutter (`flutter.minSdkVersion`) |
| targetSdk | **36** | valor por defecto de Flutter (`flutter.targetSdkVersion`) |
| NDK | **28.2.13676358** | valor por defecto de Flutter |
| Android SDK | platform **36** · build-tools **35.0.0** | `flutter doctor -v` |

> Los valores de SDK Android no están escritos a mano en el proyecto: se toman
> de la versión de Flutter. Si se actualiza Flutter, cambian. Por eso la versión
> de Flutter es la que manda y está fijada en `pubspec.yaml`.

## Instalación (Ubuntu / Debian)

```bash
# Flutter 3.41.7
git clone -b 3.41.7 https://github.com/flutter/flutter.git ~/tools/flutter
echo 'export PATH="$HOME/tools/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Java 17
sudo apt install openjdk-17-jdk

# Paquetes de Android
sdkmanager "platform-tools" \
           "platforms;android-36" \
           "build-tools;35.0.0" \
           "ndk;28.2.13676358"

# Dependencias del proyecto
cd ~/dev/parkingo-app
flutter pub get
```

## Verificación

```bash
flutter --version          # 3.41.7 / Dart 3.11.5
java -version              # 17
flutter doctor -v          # Android toolchain en verde
flutter analyze            # sin errores
flutter test               # pruebas de auth
```

## `local.properties`

`android/local.properties` lo genera Flutter y **no se versiona**. Contiene rutas
de esta máquina:

```properties
sdk.dir=/home/<usuario>/Android/Sdk
flutter.sdk=/home/<usuario>/tools/flutter
```

En otra máquina se regenera solo al ejecutar `flutter pub get` o al abrir el
proyecto en Android Studio.

## Reproducibilidad

- `pubspec.lock` **sí** se versiona: fija las versiones exactas de los paquetes.
- No ejecutar `flutter pub upgrade` sin revisar el diff del lock.
- El wrapper de Gradle (`gradlew`) y su `gradle-wrapper.properties` se
  versionan: no hace falta instalar Gradle aparte.

## Consistencia de versión

Hay dos números distintos:

| Lugar | Valor |
|---|---|
| `pubspec.yaml` (`version:`) | `1.0.0+1` — versión de build |
| `AppConstants.appVersion` | `2.4.0` — versión que muestra la app |

No es un error de compilación, pero conviene unificarlos antes de publicar en
Play Store. La fuente de verdad para la tienda es `pubspec.yaml`; el texto de
`appVersion` es solo visual.
