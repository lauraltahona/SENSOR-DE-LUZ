import 'package:flutter/material.dart';
import 'package:light_sensor/light_sensor.dart';
import 'package:screen_brightness/screen_brightness.dart';

void main() {
  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PantallaSensor(),
    );
  }
}

class PantallaSensor extends StatefulWidget {
  const PantallaSensor({Key? key}) : super(key: key);

  @override
  _PantallaSensorState createState() => _PantallaSensorState();
}

class _PantallaSensorState extends State<PantallaSensor> {
  double lux = 0;
  bool tieneSensor = false;
  bool modoOscuro = false;

  @override
  void initState() {
    super.initState();
    iniciarSensor();
  }

  Future<void> iniciarSensor() async {
    bool disponible = await LightSensor.hasSensor();
    setState(() => tieneSensor = disponible);

    if (disponible) {
      LightSensor.luxStream().listen((valor) async {
        setState(() {
          lux = valor.toDouble();
          modoOscuro = lux < 400; // 🌙 menos luz = modo oscuro
        });

        // 🔆 Ajuste automático de brillo
        double brillo;
        if (lux < 100) {
          brillo = 0.2;
        } else if (lux < 400) {
          brillo = 0.5;
        } else {
          brillo = 1.0;
        }

        // Aplica brillo de pantalla (requiere permisos en Android)
        try {
          await ScreenBrightness().setScreenBrightness(brillo);
        } catch (e) {
          print("⚠️ No se pudo ajustar el brillo: $e");
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color textoColor = modoOscuro ? Colors.white : Colors.black;
    final Color fondoColor = modoOscuro ? Colors.black : Colors.white;

    return Scaffold(
      backgroundColor: fondoColor,
      appBar: AppBar(
        title: const Text('Sensor de Luz Ambiental'),
        backgroundColor: modoOscuro ? Colors.grey[900] : Colors.blue,
      ),
      body: Center(
        child: tieneSensor
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    lux.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.bold,
                      color: textoColor,
                    ),
                  ),
                  Text(
                    'LUX',
                    style: TextStyle(fontSize: 30, color: textoColor.withOpacity(0.7)),
                  ),
                  const SizedBox(height: 30),
                  Text(
                    modoOscuro ? '🌙 Modo Oscuro' : '☀️ Modo Claro',
                    style: TextStyle(
                      fontSize: 35,
                      fontWeight: FontWeight.bold,
                      color: textoColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Brillo adaptado automáticamente según la luz ambiental',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textoColor.withOpacity(0.7),
                      fontSize: 16,
                    ),
                  ),
                ],
              )
            : const Text(
                "Tu dispositivo no tiene sensor de luz",
                style: TextStyle(fontSize: 20),
              ),
      ),
    );
  }
}
