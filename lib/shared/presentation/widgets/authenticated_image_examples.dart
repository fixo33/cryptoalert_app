// Ejemplo de conversión de URLs en AuthenticatedImage

/*
CASOS DE USO Y CONVERSIONES:

1. URL con localhost:
   Entrada: "http://localhost:3000/chart-analysis/images/68de63ec40b34af509dcb04a"
   Salida:  "http://192.168.100.238:3000/chart-analysis/images/68de63ec40b34af509dcb04a"

2. URL con 127.0.0.1:
   Entrada: "http://127.0.0.1:3000/api/images/chart.png"
   Salida:  "http://192.168.100.238:3000/api/images/chart.png"

3. URL relativa con /: 
   Entrada: "/chart-analysis/images/68de63ec40b34af509dcb04a"
   Salida:  "http://192.168.100.238:3000/chart-analysis/images/68de63ec40b34af509dcb04a"

4. URL relativa sin /:
   Entrada: "chart-analysis/images/68de63ec40b34af509dcb04a"
   Salida:  "http://192.168.100.238:3000/chart-analysis/images/68de63ec40b34af509dcb04a"

5. URL ya correcta:
   Entrada: "http://192.168.100.238:3000/chart-analysis/images/68de63ec40b34af509dcb04a"
   Salida:  "http://192.168.100.238:3000/chart-analysis/images/68de63ec40b34af509dcb04a" (sin cambios)

6. URL externa:
   Entrada: "https://api.external.com/image.png"
   Salida:  "https://api.external.com/image.png" (sin cambios)

FUNCIONAMIENTO:
- El widget AuthenticatedImage ahora procesa automáticamente todas las URLs
- Reemplaza localhost/127.0.0.1 con la IP configurada en Environment.baseUrl
- Agrega la baseUrl a rutas relativas
- Mantiene URLs externas sin modificar
- Sigue agregando el Bearer token en todos los casos
*/
