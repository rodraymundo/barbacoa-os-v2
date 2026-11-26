/// Texto de Términos y condiciones (se muestra en login y en Perfil).
const terminosTitulo = 'Términos y condiciones de uso';

const terminosSecciones = <(String, String)>[
  ('1. Objeto',
      'Barbacoa OS es un sistema de apoyo para la operación de un restaurante: toma de órdenes por mesa, '
          'comunicación con cocina, historial de pedidos y soporte técnico. Esta aplicación móvil está dirigida '
          'al personal con rol de mesero.'),
  ('2. Cuenta y acceso',
      'Tu cuenta es personal e intransferible. Eres responsable de mantener tu contraseña en secreto y de las '
          'acciones realizadas con tu sesión. Si sospechas un uso indebido, cambia tu contraseña desde Perfil y '
          'avisa al administrador.'),
  ('3. Uso permitido',
      'La aplicación debe usarse únicamente para las tareas del restaurante. No está permitido intentar acceder '
          'a información de otros usuarios, alterar pedidos que no te corresponden ni afectar el funcionamiento '
          'del servicio.'),
  ('4. Datos que se tratan',
      'Se almacenan tu nombre, tu usuario, los pedidos que registras y las solicitudes de soporte que envías. '
          'La contraseña se guarda cifrada en el servidor y nunca en el teléfono; en el dispositivo solo se '
          'conserva la sesión (token) y tu nombre.'),
  ('5. Cámara y permisos',
      'La cámara se usa únicamente para leer el código QR de las mesas. No se toman ni se guardan fotografías '
          'ni videos. El permiso de Internet se usa para comunicarse con el servidor del restaurante.'),
  ('6. Disponibilidad',
      'El servicio depende de la conexión a Internet y del servidor. Puede haber interrupciones o demoras; '
          'cuando no hay conexión la aplicación te lo informa y no confirma operaciones que no se completaron.'),
  ('7. Soporte',
      'Puedes reportar problemas desde Perfil > Soporte técnico. El administrador revisará tu solicitud y '
          'responderá en la misma sección.'),
  ('8. Cambios a estos términos',
      'Los términos pueden actualizarse. El uso continuo de la aplicación implica la aceptación de la versión '
          'vigente.'),
];
