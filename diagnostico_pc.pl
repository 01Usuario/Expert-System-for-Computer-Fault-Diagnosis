:- encoding(utf8).
/*  ==========================================================================
    SISTEMA EXPERTO PARA DIAGNÓSTICO DE FALLAS DE COMPUTADORA
    Paradigma: Programación Lógica (Prolog / SWI-Prolog)

    Uso:   ?- [diagnostico_pc].
           ?- iniciar.
    ========================================================================== */

:- use_module(library(readutil)).
:- use_module(library(apply)).
:- use_module(library(lists)).

% Base de datos dinámica: respuestas del usuario (metaprogramación)
:- dynamic si/1, no/1.

/* ==========================================================================
   1. BASE DE CONOCIMIENTO
   ========================================================================== */

% sintoma(Id, Pregunta)  -- el orden de las cláusulas es el orden de las preguntas
sintoma(es_laptop,            '¿El equipo es una laptop (portátil con batería)?').
sintoma(no_enciende,          '¿La PC no enciende en absoluto (sin luces ni ventiladores)?').
sintoma(enciende_sin_video,   '¿Enciende y los ventiladores giran, pero no hay imagen?').
sintoma(pitidos,              '¿Emite pitidos al encender?').
sintoma(olor_quemado,         '¿Percibes olor a quemado o ves componentes dañados?').
sintoma(se_apaga_sola,        '¿Se apaga sola de forma repentina?').
sintoma(bateria_dura_poco,    '¿La batería dura mucho menos que antes?').
sintoma(se_apaga_sin_cargador,'¿Se apaga al desconectar el cargador?').
sintoma(no_carga,             '¿No carga al conectar el cargador o el indicador no cambia?').
sintoma(bateria_hinchada,     '¿La batería se ve hinchada o deforma la tapa o el touchpad?').
sintoma(reinicios_aleatorios, '¿Se reinicia sola sin previo aviso?').
sintoma(pantalla_azul,        '¿Aparecen pantallas azules de error?').
sintoma(artefactos_video,     '¿Ves rayas, parpadeos o colores extraños en pantalla?').
sintoma(bajo_carga,           '¿Falla sobre todo en tareas pesadas (juegos, edición, etc.)?').
sintoma(temperatura_alta,     '¿El equipo se siente muy caliente al tacto?').
sintoma(ventilador_ruidoso,   '¿Los ventiladores suenan muy fuerte o giran al máximo?').
sintoma(ruidos_disco,         '¿Escuchas clics o ruidos raros provenientes del disco duro?').
sintoma(lentitud_extrema,     '¿El equipo está extremadamente lento?').
sintoma(no_arranca_so,        '¿Muestra "no boot device" o el sistema operativo no carga?').
sintoma(archivos_corruptos,   '¿Hay archivos que desaparecen o se corrompen?').
sintoma(programas_se_cierran, '¿Los programas se cierran solos o se congelan?').
sintoma(puertos_fallan,       '¿Fallan puertos USB, audio o ranuras de forma intermitente?').
sintoma(bios_reinicia,        '¿Se pierde la fecha/hora o la BIOS vuelve a valores de fábrica?').
sintoma(condensadores_hinchados,'¿Ves condensadores hinchados o con fugas en la placa madre?').
sintoma(publicidad_emergente, '¿Aparece publicidad emergente o programas que no instalaste?').
sintoma(actualizacion_reciente,'¿Los problemas empezaron tras instalar una actualización o programa?').

% falla(Id, Nombre, PuntajeBase, SintomasAsociados)
falla(fuente_poder,       'Falla de la fuente de poder', 60,
      [no_enciende, se_apaga_sola, olor_quemado, bajo_carga]).
falla(ram,                'Memoria RAM defectuosa o mal conectada', 55,
      [pitidos, pantalla_azul, reinicios_aleatorios, enciende_sin_video, programas_se_cierran]).
falla(tarjeta_video,      'Falla de la tarjeta de video', 55,
      [enciende_sin_video, artefactos_video, pantalla_azul, bajo_carga]).
falla(sobrecalentamiento, 'Sobrecalentamiento', 50,
      [temperatura_alta, ventilador_ruidoso, se_apaga_sola, bajo_carga, lentitud_extrema]).
falla(disco_duro,         'Falla del disco duro', 55,
      [ruidos_disco, lentitud_extrema, no_arranca_so, archivos_corruptos, pantalla_azul]).
falla(sistema_operativo,  'Sistema operativo dañado', 45,
      [no_arranca_so, pantalla_azul, archivos_corruptos, actualizacion_reciente]).
falla(bateria,            'Batería defectuosa o agotada (laptop)', 50,
      [es_laptop, bateria_dura_poco, se_apaga_sin_cargador, no_carga, bateria_hinchada]).
falla(placa_madre,        'Falla de la placa madre', 50,
      [no_enciende, enciende_sin_video, reinicios_aleatorios, puertos_fallan,
       bios_reinicia, condensadores_hinchados]).
falla(software,           'Problemas de software o malware', 40,
      [programas_se_cierran, lentitud_extrema, publicidad_emergente, actualizacion_reciente]).

% requisito(Falla, Sintoma): síntoma necesario; si el usuario dice "no", se descarta.
requisito(sobrecalentamiento, temperatura_alta).
requisito(bateria,            es_laptop).

% incompatible(Falla, Sintoma): si el síntoma está presente, la falla es imposible.
incompatible(sistema_operativo, no_enciende).
incompatible(software,          no_enciende).
incompatible(disco_duro,        no_enciende).
incompatible(tarjeta_video,     no_enciende).
incompatible(software,          enciende_sin_video).
incompatible(software,          pitidos).
incompatible(sistema_operativo, pitidos).
incompatible(sistema_operativo, enciende_sin_video).
incompatible(software,          condensadores_hinchados).
incompatible(sistema_operativo, condensadores_hinchados).

% solucion(Falla, PlanDeAccion)
solucion(fuente_poder, [
    'Verifica el cable de alimentación, la regleta y el interruptor trasero.',
    'Prueba la fuente con otra compatible o con un probador de fuentes.',
    'Reemplaza la fuente de poder si no entrega voltajes estables.']).
solucion(ram, [
    'Apaga y desconecta la PC; retira los módulos de RAM.',
    'Limpia los contactos dorados con alcohol isopropílico y reinsértalos.',
    'Prueba cada módulo por separado (o ejecuta MemTest86) y reemplaza el defectuoso.']).
solucion(tarjeta_video, [
    'Reasienta la tarjeta de video y revisa los cables de alimentación PCIe.',
    'Actualiza o reinstala los drivers de video (usa DDU en modo seguro).',
    'Prueba con otro monitor/cable o con otra tarjeta; reemplázala si persiste.']).
solucion(sobrecalentamiento, [
    'Limpia el polvo de ventiladores y disipadores con aire comprimido.',
    'Reemplaza la pasta térmica del procesador (y GPU si aplica).',
    'Verifica que los ventiladores giren y mejora el flujo de aire del gabinete.']).
solucion(disco_duro, [
    'Respalda de inmediato tus datos importantes.',
    'Revisa el estado SMART con CrystalDiskInfo o smartctl.',
    'Reemplaza el disco (idealmente por un SSD) y reinstala el sistema.']).
solucion(sistema_operativo, [
    'Arranca desde un medio de instalación y usa la reparación de inicio.',
    'Ejecuta "sfc /scannow" y "DISM /RestoreHealth" si puedes entrar.',
    'Como último recurso, respalda tus datos y reinstala el sistema operativo.']).
solucion(bateria, [
    'Si está hinchada, deja de usarla de inmediato y no la perfores ni la cargues.',
    'Prueba la laptop solo con el cargador (sin batería) y revisa el estado con el informe de batería del sistema.',
    'Reemplaza la batería por una original o compatible de calidad; verifica también el cargador.']).
solucion(placa_madre, [
    'Desconecta todo y revisa visualmente la placa: condensadores hinchados, quemaduras o fugas.',
    'Reinicia la BIOS (quita la pila CMOS unos minutos) y prueba con RAM, video y fuente mínimos.',
    'Si persiste, lleva la placa a un técnico o reemplázala por una compatible con tu procesador y RAM.']).
solucion(software, [
    'Desinstala programas sospechosos o recientes.',
    'Analiza el equipo con un antivirus/antimalware actualizado.',
    'Restaura el sistema a un punto anterior o actualiza los programas afectados.']).

/* ==========================================================================
   2. REGLAS DE DESCARTE  (negación como fracaso finito + corte)
   ========================================================================== */

% Una falla se descarta si un síntoma requisito fue negado...
descartada(Falla) :-
    requisito(Falla, S),
    no(S), !.
% ...o si hay un síntoma presente que la hace imposible.
descartada(Falla) :-
    incompatible(Falla, S),
    si(S), !.

% Un síntoma es relevante si pertenece a alguna falla NO descartada.
% El corte evita seguir buscando una vez que se encuentra una falla viva.
relevante(S) :-
    falla(F, _, _, Sintomas),
    memberchk(S, Sintomas),
    \+ descartada(F), !.

/* ==========================================================================
   3. INTERACCIÓN CON EL USUARIO (predicados dinámicos)
   ========================================================================== */

iniciar :-
    limpiar,
    banner,
    hacer_preguntas,
    nl,
    diagnosticar.

limpiar :- retractall(si(_)), retractall(no(_)).

banner :-
    nl,
    writeln('=============================================='),
    writeln('  SISTEMA EXPERTO - DIAGNÓSTICO DE PC'),
    writeln('=============================================='),
    writeln('Responde cada pregunta con "si" o "no".'), nl.

hacer_preguntas :-
    forall(sintoma(S, Pregunta),
           (   relevante(S)
           ->  preguntar(S, Pregunta)
           ;   true
           )).

% Si ya se respondió, no se vuelve a preguntar (corte).
preguntar(S, _) :- ( si(S) ; no(S) ), !.
preguntar(S, Pregunta) :-
    format('~w (si/no)~n> ', [Pregunta]),
    leer_respuesta(R),
    registrar(S, R).

registrar(S, si) :- assertz(si(S)).
registrar(S, no) :- assertz(no(S)).

leer_respuesta(R) :-
    read_line_to_string(user_input, L0),
    (   L0 == end_of_file
    ->  R = no
    ;   string_lower(L0, L1),
        normalize_space(string(L), L1),
        clasificar(L, R)
    ).

clasificar(L, si) :- member(L, ["si", "sí", "s", "y", "yes"]), !.
clasificar(L, no) :- member(L, ["no", "n"]), !.
clasificar(_, R)  :-
    write('Por favor responde "si" o "no".\n> '),
    leer_respuesta(R).

/* ==========================================================================
   4. PUNTUACIÓN PONDERADA Y ORDENAMIENTO
   ========================================================================== */

bono_total(20).   % bono si se cumplen todos los síntomas

% puntaje(Falla, Puntos, Cumplidos, Total)
puntaje(Falla, Puntos, Cumplidos, Total) :-
    falla(Falla, _, Base, Sintomas),
    length(Sintomas, Total),
    include(si, Sintomas, Presentes),
    length(Presentes, Cumplidos),
    bono_total(B),
    (   Cumplidos =:= Total -> Bono = B ; Bono = 0 ),
    Puntos is Base * Cumplidos / Total + Bono.

% candidato(Falla, Puntos): fallas viables con al menos un síntoma
candidato(Falla, Puntos) :-
    falla(Falla, _, _, _),
    \+ descartada(Falla),
    puntaje(Falla, Puntos, Cumplidos, _),
    Cumplidos > 0.

diagnosticar :-
    findall(P-F, candidato(F, P), Lista),
    (   Lista == []
    ->  writeln('No se encontraron fallas probables con los síntomas indicados.'),
        writeln('Se recomienda llevar el equipo a revisión técnica.')
    ;   sort(1, @>=, Lista, Ordenados),
        writeln('--------------- DIAGNÓSTICOS (de mayor a menor probabilidad) ---------------'),
        mostrar(Ordenados, 1)
    ).

mostrar([], _).
mostrar([Puntos-Falla | Resto], N) :-
    falla(Falla, Nombre, _, _),
    puntaje(Falla, _, Cumplidos, Total),
    nl,
    format('#~d  ~w~n', [N, Nombre]),
    format('    Puntuación: ~1f   (síntomas cumplidos: ~d de ~d)~n', [Puntos, Cumplidos, Total]),
    writeln('    Plan de acción:'),
    solucion(Falla, Pasos),
    mostrar_pasos(Pasos, 1),
    N1 is N + 1,
    mostrar(Resto, N1).

mostrar_pasos([], _).
mostrar_pasos([Paso | Resto], K) :-
    format('      ~d. ~w~n', [K, Paso]),
    K1 is K + 1,
    mostrar_pasos(Resto, K1).

:- initialization((writeln('Sistema cargado. Escribe: ?- iniciar.'))).