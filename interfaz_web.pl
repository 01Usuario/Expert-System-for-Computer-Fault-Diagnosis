:- encoding(utf8).
/*  ==========================================================================
    INTERFAZ WEB PARA EL SISTEMA EXPERTO DE DIAGNÓSTICO DE PC
    ========================================================================== */

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/html_write)).
:- use_module(library(http/http_parameters)).

:- [diagnostico_pc].          % motor de inferencia y base de conocimiento

/* ==========================================================================
   1. RUTAS
   ========================================================================== */

:- http_handler(root(.),            pagina_inicio,    []).
:- http_handler(root(iniciar),      iniciar_web,      []).
:- http_handler(root(pregunta),     pagina_pregunta,  []).
:- http_handler(root(responder),    responder_web,    []).
:- http_handler(root(resultado),    pagina_resultado, []).
:- http_handler(root('estilo.css'), estilo,           []).

servidor :- servidor(8080).

servidor(Puerto) :-
    http_server(http_dispatch, [port(Puerto)]),
    format('~nServidor activo. Abre en tu navegador: http://localhost:~w~n', [Puerto]).

/* ==========================================================================
   2. LÓGICA DE LA INTERFAZ (reutiliza relevante/1, descartada/1, candidato/2)
   ========================================================================== */

% Siguiente pregunta: síntoma sin responder que aún sea relevante.
% \+ evita repetir preguntas; el corte se queda con la primera.
siguiente_pregunta(S, Texto) :-
    sintoma(S, Texto),
    \+ si(S),
    \+ no(S),
    relevante(S), !.

% "no_enciende" -> "no enciende"
etiqueta(Id, Etiqueta) :-
    atomic_list_concat(Partes, '_', Id),
    atomic_list_concat(Partes, ' ', Etiqueta).

motivo_descarte(F, Texto) :-
    requisito(F, S), no(S), !,
    etiqueta(S, E),
    format(atom(Texto), 'Necesita "~w" y respondiste que no.', [E]).
motivo_descarte(F, Texto) :-
    incompatible(F, S), si(S), !,
    etiqueta(S, E),
    format(atom(Texto), 'Es incompatible con "~w", que sí presentas.', [E]).

/* ==========================================================================
   3. MANEJADORES (una función por página)
   ========================================================================== */

pagina_inicio(_Request) :-
    pagina('Inicio',
        [ p(class(sub),
            'Responde unas preguntas sobre el comportamiento de tu equipo y el sistema
             inferirá las fallas más probables, junto con un plan de reparación.'),
          a([class(boton), href('/iniciar')], 'Iniciar diagnóstico')
        ]).

iniciar_web(Request) :-
    limpiar,
    http_redirect(see_other, '/pregunta', Request).

pagina_pregunta(Request) :-
    (   siguiente_pregunta(S, Texto)
    ->  aggregate_all(count, (si(_) ; no(_)), Respondidas),
        N is Respondidas + 1,
        format(atom(HrefSi), '/responder?id=~w&r=si', [S]),
        format(atom(HrefNo), '/responder?id=~w&r=no', [S]),
        pagina('Pregunta',
            [ p(class(progreso), ['Pregunta ', N]),
              h2(Texto),
              div(class(botones),
                  [ a([class('boton si'), href(HrefSi)], 'Sí'),
                    a([class('boton no'), href(HrefNo)], 'No')
                  ]),
              a([class(enlace), href('/')], 'Reiniciar')
            ])
    ;   http_redirect(see_other, '/resultado', Request)
    ).

responder_web(Request) :-
    http_parameters(Request, [ id(Id, [atom]),
                               r(R,   [oneof([si, no])]) ]),
    (   sintoma(Id, _),
        \+ si(Id),
        \+ no(Id)
    ->  registrar(Id, R)
    ;   true
    ),
    http_redirect(see_other, '/pregunta', Request).

pagina_resultado(_Request) :-
    findall(P-F, candidato(F, P), Lista),
    (   Lista == []
    ->  Tarjetas = [ div(class(tarjeta),
                         [ h2('Sin diagnóstico concluyente'),
                           p('No se encontraron fallas probables con los síntomas indicados.
                              Se recomienda llevar el equipo a revisión técnica.')
                         ]) ]
    ;   sort(1, @>=, Lista, Ordenados),
        tarjetas(Ordenados, 1, Tarjetas)
    ),
    findall(li([b(Nombre), ': ', Motivo]),
            ( falla(F, Nombre, _, _),
              descartada(F),
              motivo_descarte(F, Motivo) ),
            Descartes),
    (   Descartes == []
    ->  SeccionDescartes = []
    ;   SeccionDescartes = [ div(class(tarjeta),
                                 [ h3('Fallas descartadas y por qué'), ul(Descartes) ]) ]
    ),
    append([ [h2(class(titulo), 'Diagnósticos, de mayor a menor probabilidad')],
             Tarjetas,
             SeccionDescartes,
             [a([class(boton), href('/iniciar')], 'Nuevo diagnóstico')]
           ], Cuerpo),
    pagina('Resultados', Cuerpo).

estilo(_Request) :-
    format('Content-Type: text/css; charset=UTF-8~n~n'),
    css(Css),
    write(Css).

/* ==========================================================================
   4. CONSTRUCCIÓN DE LA PÁGINA
   ========================================================================== */

pagina(Titulo, Cuerpo) :-
    reply_html_page(
        [ title(['Diagnóstico de PC - ', Titulo]),
          meta([name(viewport), content('width=device-width, initial-scale=1')]),
          link([rel(stylesheet), href('/estilo.css')])
        ],
        [ div(class(contenedor),
              [ h1('Sistema Experto: Diagnóstico de PC'),
                div(class(panel), Cuerpo),
                p(class(pie), 'Herramienta orientativa; no reemplaza la revisión de un técnico.')
              ])
        ]).

tarjetas([], _, []).
tarjetas([P-F | Resto], N, [Tarjeta | Tarjetas]) :-
    tarjeta(N, P, F, Tarjeta),
    N1 is N + 1,
    tarjetas(Resto, N1, Tarjetas).

tarjeta(N, Puntos, Falla,
        div(class(tarjeta),
            [ h2([span(class(num), N), ' ', Nombre]),
              div(class(barra), div([class(relleno), style(Estilo)], [])),
              p(class(detalle),
                [ 'Puntuación: ', PuntosTxt, ' de ', Max,
                  ' · síntomas cumplidos: ', Cumplidos, ' de ', Total ]),
              h3('Síntomas que coinciden'),
              ul(Coinciden),
              h3('Plan de acción'),
              ol(Pasos)
            ])) :-
    falla(Falla, Nombre, Base, Sintomas),
    puntaje(Falla, _, Cumplidos, Total),
    bono_total(Bono),
    Max is Base + Bono,
    Porcentaje is float(Puntos) / Max * 100,
    format(atom(Estilo), 'width: ~0f%', [Porcentaje]),
    format(atom(PuntosTxt), '~1f', [Puntos]),
    include(si, Sintomas, Presentes),
    findall(li(E), ( member(S, Presentes), etiqueta(S, E) ), Coinciden),
    solucion(Falla, Lista),
    findall(li(Paso), member(Paso, Lista), Pasos).

css('
body { margin: 0; background: #f2f4f8; color: #1f2937;
       font-family: system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }
.contenedor { max-width: 720px; margin: 0 auto; padding: 24px 16px 40px; }
h1 { font-size: 1.5rem; text-align: center; margin: 8px 0 20px; }
.panel { background: #fff; border-radius: 14px; padding: 24px;
         box-shadow: 0 2px 10px rgba(0,0,0,.08); }
.sub { font-size: 1.05rem; line-height: 1.5; }
.progreso { color: #6b7280; font-size: .9rem; margin: 0 0 4px; }
h2 { font-size: 1.3rem; margin: 8px 0 18px; }
h3 { font-size: 1rem; margin: 16px 0 6px; color: #374151; }
.botones { display: flex; gap: 12px; margin-bottom: 16px; }
.boton { display: inline-block; text-decoration: none; text-align: center;
         padding: 12px 28px; border-radius: 10px; font-weight: 600;
         background: #2563eb; color: #fff; }
.botones .boton { flex: 1; }
.boton.si { background: #16a34a; }
.boton.no { background: #dc2626; }
.boton:hover { opacity: .9; }
.enlace { color: #6b7280; font-size: .9rem; }
.tarjeta { border: 1px solid #e5e7eb; border-radius: 12px; padding: 16px 18px;
           margin: 14px 0; }
.tarjeta h2 { margin: 0 0 10px; font-size: 1.15rem; }
.num { display: inline-block; background: #2563eb; color: #fff; border-radius: 50%;
       width: 1.8em; height: 1.8em; line-height: 1.8em; text-align: center;
       font-size: .85em; margin-right: 6px; }
.barra { background: #e5e7eb; border-radius: 8px; height: 12px; overflow: hidden; }
.relleno { background: #2563eb; height: 100%; }
.detalle { color: #6b7280; font-size: .9rem; margin: 8px 0 0; }
ul, ol { margin: 4px 0; padding-left: 22px; line-height: 1.5; }
.titulo { margin-top: 0; }
.pie { text-align: center; color: #9ca3af; font-size: .8rem; margin-top: 18px; }
').

:- initialization(servidor).
