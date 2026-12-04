String translateSpeechError(String errorMsg) =>
    switch (errorMsg.toLowerCase()) {
      'error_permission' => 'Se denegó el permiso del micrófono. Actívalo en la configuración del dispositivo.',
      'error_audio_error' => 'No se pudo acceder al micrófono. Comprueba que otra aplicación no lo esté usando.',
      'error_language_not_supported' || 'error_language_unavailable' => 'El dispositivo no tiene disponible un idioma compatible para el reconocimiento.',
      'error_network' || 'error_network_timeout' =>
        'No se pudo conectar al servicio de reconocimiento de voz.',
      'error_speech_recognizer_disabled' =>
        'El reconocimiento de voz está desactivado en el dispositivo.',
      _ => 'El reconocimiento de voz no está disponible. Comprueba los permisos y vuelve a intentarlo.',
    };
