// Esperamos a que todo el contenido de la página se cargue
document.addEventListener('DOMContentLoaded', () => {

    // Obtenemos referencias a los elementos del formulario y de resultados
    const form = document.getElementById('contrato-form');
    const resultadoDiv = document.getElementById('resultado');
    const statusDiv = document.getElementById('status');

    // Añadimos un "escuchador" para el evento de envío del formulario
    form.addEventListener('submit', async (event) => {
        // Prevenimos que la página se recargue, que es el comportamiento por defecto
        event.preventDefault();

        // Mostramos un mensaje de carga
        statusDiv.textContent = 'Generando contrato... ⏳';
        resultadoDiv.textContent = '';

        // 1. Recolectamos los datos del formulario
        const acreedor = document.getElementById('direccion_acreedor').value;
        const deudor = document.getElementById('direccion_deudor').value;
        const monto = document.getElementById('monto_eth').value;
        const penalizacion = document.getElementById('penalizacion_porcentaje').value;
        const fechaLimiteISO = document.getElementById('fecha_limite').value;

        // 2. Convertimos la fecha a formato UNIX Timestamp (segundos)
        // El formulario nos da una fecha como "2025-10-29T15:00"
        // El backend espera segundos desde 1970 (Ej: 1767225600)
        const fechaLimiteUnix = Math.floor(new Date(fechaLimiteISO).getTime() / 1000);

        // 3. Creamos el objeto de datos que enviaremos al backend
        const datosContrato = {
            direccion_acreedor: acreedor,
            direccion_deudor: deudor,
            monto_eth: monto,
            fecha_limite_unix: fechaLimiteUnix.toString(),
            penalizacion_porcentaje: penalizacion
        };

        try {
            // 4. Hacemos la petición POST a nuestro servidor Python usando fetch
            const response = await fetch('http://127.0.0.1:5001/generar_contrato', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json',
                },
                body: JSON.stringify(datosContrato),
            });

            // 5. Manejamos la respuesta del servidor
            const data = await response.json();

            if (response.ok) {
                // Si todo salió bien, mostramos el código
                statusDiv.textContent = '✅ ¡Contrato generado exitosamente!';
                resultadoDiv.textContent = data.codigo_solidity;
            } else {
                // Si hubo un error, lo mostramos
                statusDiv.textContent = '❌ Error al generar el contrato.';
                resultadoDiv.textContent = `Error: ${data.error}`;
            }
        } catch (error) {
            // Manejamos errores de red (ej. si el servidor Python no está corriendo)
            statusDiv.textContent = '❌ Error de conexión.';
            resultadoDiv.textContent = 'No se pudo conectar con el servidor. ¿Está `app.py` en ejecución?';
            console.error('Error de fetch:', error);
        }
    });
});