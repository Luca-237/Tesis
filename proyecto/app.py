# app.py
# Importamos Flask para crear nuestro servidor web y la librería para manejar plantillas
from flask import Flask, request, jsonify
from jinja2 import Environment, FileSystemLoader

app = Flask(__name__)

# Configuramos Jinja2 para usar plantillas de Solidity
# Esto nos permite insertar variables de Python en un archivo de texto (nuestra plantilla de contrato)
env = Environment(loader=FileSystemLoader('.'))
template = env.get_template('contrato_plazo_fijo_template.sol')

@app.route('/generar_contrato', methods=['POST'])
def generar_contrato():
    """
    Este endpoint recibe los datos del contrato desde la interfaz del abogado,
    genera el código Solidity y lo devuelve.
    """
    try:
        # 1. Obtener los datos del formulario web
        datos = request.json
        direccion_acreedor = datos['direccion_acreedor']
        direccion_deudor = datos['direccion_deudor']
        monto_wei = int(datos['monto_eth']) * (10**18)  # Convertimos ETH a Wei (la unidad mínima)
        fecha_limite_unix = int(datos['fecha_limite_unix'])
        penalizacion_porcentaje = int(datos['penalizacion_porcentaje'])

        # 2. Validar los datos (muy importante en una aplicación real)
        if not all([direccion_acreedor, direccion_deudor, monto_wei, fecha_limite_unix]):
            return jsonify({"error": "Faltan datos"}), 400

        # 3. Generar el código Solidity usando la plantilla
        codigo_solidity = template.render(
            direccion_acreedor=direccion_acreedor,
            direccion_deudor=direccion_deudor,
            monto_a_pagar_wei=monto_wei,
            fecha_limite=fecha_limite_unix,
            penalizacion=penalizacion_porcentaje
        )

        # 4. Devolver el código generado y un mensaje de éxito
        return jsonify({
            "mensaje": "Código del Smart Contract generado exitosamente.",
            "codigo_solidity": codigo_solidity
        })

    except Exception as e:
        return jsonify({"error": str(e)}), 500

# app.py (final del archivo)

if __name__ == '__main__':
    # Definimos el host y el puerto para tener un control más claro
    host = '127.0.0.1'
    port = 5001

    # Imprimimos un mensaje amigable en la terminal al iniciar
    print("="*50)
    print("🚀 Servidor de Generación de Smart Contracts iniciado.")
    print(f"   Escuchando peticiones en: http://{host}:{port}")
    print(f"   Endpoint disponible: /generar_contrato (vía POST)")
    print("   Presiona CTRL+C para detener el servidor.")
    print("="*50)

    # Ejecutamos el servidor con nuestra configuración
    app.run(host=host, port=port, debug=True)