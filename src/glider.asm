; ==========================================================================
; Glider - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 8010h
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x85ff  (1519 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE Y LA VUELTA DEL JUEGO =====
; ----------------------------------------------------------------------
inicio:		; vuelve a la portada
	call prepara_la_maquina		;8010   ; prepara el VDP, el sonido y la interrupcion
	jp sube_todos_los_dibujos		;8013
vuelta_del_juego:		; una vuelta mas
	ld hl,00700h		;8016   ; 1.792 pasos
espera_de_la_vuelta:
	dec hl			;8019
	ld a,l			;801a
	or h			;801b   ; hasta cero
	jr nz,espera_de_la_vuelta		;801c
	ld a,(0e000h)		;801e   ; cuenta de diez: lo que dura una vuelta
	inc a			;8021
	ld (0e000h),a		;8022   ; cuenta de diez: lo que dura una vuelta
	cp 00ah		;8025   ; diez esperas por vuelta
	jp nz,sigue_la_vuelta		;8027
	xor a			;802a
	ld (0e000h),a		;802b   ; cuenta de diez: lo que dura una vuelta
	call cambia_el_viento		;802e   ; el viento: gira un poco y, a veces, empuja
	call mira_el_boton		;8031   ; el boton: despega, aterriza o suelta la bomba
	call mueve_el_avion		;8034   ; mueve el avion, o reposta si esta parado en la gasolinera
	call dibuja_el_avion		;8037   ; coloca la pantalla en el mapa y dibuja el avion
	call dibuja_la_sombra		;803a   ; dibuja la sombra, mas lejos cuanto mas alto
	call punto_en_el_mapa_pequeno		;803d   ; el punto blanco del mapa y el de la altitud
	call sube_el_mapa		;8040   ; copia a la pantalla el trozo de mapa que toca
	ld a,(0e025h)		;8043   ; esta volando
	or a			;8046   ; volando no mira lo que pisa
	jr nz,segunda_mitad_de_la_vuelta		;8047
	call mira_lo_que_pisa		;8049   ; en tierra: solo vale pista, pista de hierba o las letras
segunda_mitad_de_la_vuelta:
	call mira_si_choca		;804c   ; mira el combustible y si el terreno es mas alto que el avion
	call lo_propio_de_cada_prueba		;804f   ; lo propio de cada prueba
	call corrientes_que_suben		;8052   ; sobre el terreno alto el aire sube
	call cuenta_el_tiempo		;8055   ; suma un segundo cada dos vueltas
	call dibuja_los_relojes		;8058   ; dibuja la flecha del viento y la aguja
	call avisos_del_panel		;805b   ; DANGER y FUEL
	call escribe_el_panel		;805e   ; altitud, combustible y luces del viento
sigue_la_vuelta:
	jp vuelta_del_juego		;8061   ; una vuelta mas

; ----------------------------------------------------------------------
; ===== EL VIENTO =====
; ----------------------------------------------------------------------
cambia_el_viento:		; el viento: gira un poco y, a veces, empuja
	ld a,(0e00eh)		;8064   ; cada cuanto cambia el viento
	dec a			;8067
	ld (0e00eh),a		;8068   ; cada cuanto cambia el viento
	ret nz			;806b
	ld a,002h		;806c   ; una de cada dos vueltas
	ld (0e00eh),a		;806e   ; cada cuanto cambia el viento
	ld a,(0e020h)		;8071   ; de donde sopla el viento, de 1 a 8
	ld b,a			;8074
	call azar		;8075   ; un numero al azar, de 0 a 15
	cp 004h		;8078   ; una de cada dieciseis veces gira a un lado
	jr z,gira_el_viento		;807a
	cp 005h		;807c   ; y otra de cada dieciseis, al otro
	jr z,gira_el_viento_al_reves		;807e
	ld a,b			;8080
	jp que_hace_el_viento		;8081
gira_el_viento:
	ld a,b			;8084
	inc a			;8085
	cp 009h		;8086   ; pasado el ocho, otra vez el uno
	jr c,que_hace_el_viento		;8088
	ld a,001h		;808a   ; norte
	jr que_hace_el_viento		;808c
gira_el_viento_al_reves:
	ld a,b			;808e
	dec a			;808f
	or a			;8090   ; por debajo del uno, el ocho
	jr nz,que_hace_el_viento		;8091
	ld a,008h		;8093   ; noroeste
que_hace_el_viento:
	ld (0e020h),a		;8095   ; de donde sopla el viento, de 1 a 8
	call azar		;8098   ; un numero al azar, de 0 a 15
	cp 002h		;809b   ; dos de cada dieciseis veces, una bajada
	jr c,corriente_hacia_abajo		;809d
	cp 007h		;809f   ; cinco de cada dieciseis, un empujon
	jr c,empujon		;80a1
	ld a,002h		;80a3   ; y las demas, calma
	ld (0e021h),a		;80a5   ; el viento: 1 hunde, 2 en calma, 3 empuja
	ret			;80a8
corriente_hacia_abajo:
	ld a,001h		;80a9   ; la luz amarilla
	ld (0e021h),a		;80ab   ; el viento: 1 hunde, 2 en calma, 3 empuja
	ld a,(0e025h)		;80ae   ; esta volando
	or a			;80b1   ; en tierra no pasa nada
	ret z			;80b2
	ld a,(0e00ah)		;80b3   ; la altitud
	dec a			;80b6   ; dos menos
	dec a			;80b7
	ld (0e00ah),a		;80b8   ; la altitud
	ret			;80bb
empujon:
	ld a,003h		;80bc   ; la luz roja
	ld (0e021h),a		;80be   ; el viento: 1 hunde, 2 en calma, 3 empuja
	ld a,(0e025h)		;80c1   ; esta volando
	or a			;80c4   ; en tierra no pasa nada
	ret z			;80c5
	ld a,(0e009h)		;80c6   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld l,a			;80c9
	ld a,(0e020h)		;80ca   ; de donde sopla el viento, de 1 a 8
	ld h,a			;80cd   ; de donde sopla
	cp l			;80ce   ; cuanto se separa del rumbo
	jr c,empujon_2		;80cf
	sub l			;80d1
	jr empujon_3		;80d2
empujon_2:
	ld a,l			;80d4
	sub h			;80d5
empujon_3:
	cp 002h		;80d6   ; de frente no empuja
	ret c			;80d8
	cp 007h		;80d9   ; casi de frente, tampoco
	ret nc			;80db
	ld a,(0e008h)		;80dc   ; la linea del avion en el mapa
	ld d,a			;80df
	ld a,(0e007h)		;80e0   ; la columna del avion en el mapa
	ld e,a			;80e3
	ld a,h			;80e4
	cp 003h		;80e5   ; viene del norte
	jr c,empuja_al_sur		;80e7
	cp 005h		;80e9   ; viene del este
	jr c,empuja_al_oeste		;80eb
	cp 007h		;80ed   ; viene del sur
	jr c,empuja_al_norte		;80ef
	inc e			;80f1   ; viene del oeste: hacia el este
	jr empujado		;80f2
empuja_al_sur:
	inc d			;80f4
	jr empujado		;80f5
empuja_al_oeste:
	dec e			;80f7
	jr empujado		;80f8
empuja_al_norte:
	dec d			;80fa
empujado:
	call mira_el_borde		;80fb   ; se sale del mapa: se acabo
	ld a,d			;80fe
	ld (0e008h),a		;80ff   ; la linea del avion en el mapa
	ld a,e			;8102
	ld (0e007h),a		;8103   ; la columna del avion en el mapa
	ret			;8106

; ----------------------------------------------------------------------
; ===== EL AVION =====
; ----------------------------------------------------------------------
mueve_el_avion:		; mueve el avion, o reposta si esta parado en la gasolinera
	ld a,(0e025h)		;8107   ; esta volando
	or a			;810a   ; volando
	jr nz,vuela_o_rueda		;810b
	ld a,(0e008h)		;810d   ; la linea del avion en el mapa
	ld d,a			;8110
	ld a,(0e007h)		;8111   ; la columna del avion en el mapa
	ld e,a			;8114
	call que_hay_en_el_mapa		;8115   ; el caracter del mapa en la linea D, columna E
	cp 0bch		;8118   ; la S de la gasolinera
	jr nz,no_reposta		;811a
	ld a,(0e037h)		;811c   ; los puntos de control que faltan
	or a			;811f   ; en la primera prueba, si no quedan puntos, ha terminado
	jr nz,reposta		;8120
	call apunta_los_puntos		;8122   ; guarda el tiempo y los puntos de la prueba
	jp prueba_superada		;8125   ; ensena los puntos y pasa a la prueba siguiente
reposta:
	ld a,001h		;8128
	ld (0e045h),a		;812a   ; esta repostando
	ld hl,(0e022h)		;812d   ; el combustible
	ld de,01b58h		;8130   ; 7.000: el deposito lleno
	call 00020h		;8133   ; BIOS DCOMPR - Compares HL with DE
	jp nc,no_reposta		;8136
	ld de,00032h		;8139   ; cincuenta por vuelta
	add hl,de			;813c
	ld (0e022h),hl		;813d   ; el combustible
	call silencio_total		;8140   ; los tres volumenes, a cero
	ld hl,098cfh		;8143   ; ruido repostar
	call toca_un_ruido		;8146   ; pone los catorce registros del PSG, del 13 al 0
	jr vuela_o_rueda		;8149
no_reposta:
	xor a			;814b
	ld (0e045h),a		;814c   ; esta repostando
vuela_o_rueda:
	ld a,(0e025h)		;814f   ; esta volando
	or a			;8152   ; en tierra, rueda
	jp z,rueda_por_tierra		;8153
	ld a,(0e008h)		;8156   ; la linea del avion en el mapa
	ld d,a			;8159
	ld a,(0e007h)		;815a   ; la columna del avion en el mapa
	ld e,a			;815d
	ld a,(0e026h)		;815e   ; el mando, volando
	cp 001h		;8161   ; adelante: pica
	jr z,pica		;8163
	cp 005h		;8165   ; atras: sube
	jr z,sube		;8167
	ld a,004h		;8169   ; la aguja, cayendo
	ld (0e040h),a		;816b   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	ld a,(0e00fh)		;816e   ; cada cuanto pierde altura
	dec a			;8171
	ld (0e00fh),a		;8172   ; cada cuanto pierde altura
	jr nz,sigue_volando		;8175
	ld a,002h		;8177   ; una de cada dos vueltas
	ld (0e00fh),a		;8179   ; cada cuanto pierde altura
	ld a,(0e00ah)		;817c   ; la altitud
	dec a			;817f   ; planeando se pierde altura
	ld (0e00ah),a		;8180   ; la altitud
sigue_volando:
	ld a,(0e01fh)		;8183   ; hacia donde se mueve
	call avanza_un_cuadro		;8186   ; avanza un caracter en la direccion A
	ret			;8189
sube:
	ld hl,(0e022h)		;818a   ; el combustible
	ld a,l			;818d
	or h			;818e   ; sin combustible no sube
	ret z			;818f
	ld bc,00010h		;8190   ; dieciseis de combustible
	sbc hl,bc		;8193
	ld (0e022h),hl		;8195   ; el combustible
	ld a,(0e00ah)		;8198   ; la altitud
	inc a			;819b   ; dos mas de altitud
	inc a			;819c
	cp 0f1h		;819d   ; 240 como mucho
	jr c,sube_2		;819f
	ld a,0f0h		;81a1   ; el techo
sube_2:
	ld (0e00ah),a		;81a3   ; la altitud
	ld a,(0e009h)		;81a6   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e01fh),a		;81a9   ; hacia donde se mueve
	call avanza_un_cuadro		;81ac   ; avanza un caracter en la direccion A
	ret			;81af
pica:
	ld a,(0e00ah)		;81b0   ; la altitud
	dec a			;81b3   ; dos menos de altitud
	dec a			;81b4
	ld (0e00ah),a		;81b5   ; la altitud
	ld a,(0e009h)		;81b8   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e01fh),a		;81bb   ; hacia donde se mueve
	call avanza_un_cuadro		;81be   ; avanza un caracter en la direccion A
	ret			;81c1
avanza_un_cuadro:		; avanza un caracter en la direccion A
	cp 001h		;81c2   ; al norte
	jr z,al_norte		;81c4
	cp 002h		;81c6   ; al noreste
	jr z,al_noreste		;81c8
	cp 003h		;81ca   ; al este
	jr z,al_este		;81cc
	cp 004h		;81ce   ; al sureste
	jr z,al_sureste		;81d0
	cp 005h		;81d2   ; al sur
	jr z,al_sur		;81d4
	cp 006h		;81d6   ; al suroeste
	jr z,al_suroeste		;81d8
	cp 007h		;81da   ; al oeste
	jr z,al_oeste		;81dc
	cp 008h		;81de   ; al noroeste
	jr z,al_noroeste		;81e0
	ret			;81e2
al_norte:
	dec d			;81e3
	jr ha_avanzado		;81e4
al_noreste:
	dec d			;81e6
	inc e			;81e7
	jr ha_avanzado		;81e8
al_este:
	inc e			;81ea
	jr ha_avanzado		;81eb
al_sureste:
	inc d			;81ed
	inc e			;81ee
	jr ha_avanzado		;81ef
al_sur:
	inc d			;81f1
	jr ha_avanzado		;81f2
al_suroeste:
	inc d			;81f4
	dec e			;81f5
	jr ha_avanzado		;81f6
al_oeste:
	dec e			;81f8
	jr ha_avanzado		;81f9
al_noroeste:
	dec d			;81fb
	dec e			;81fc
ha_avanzado:
	call mira_el_borde		;81fd   ; se sale del mapa: se acabo
	ld a,d			;8200
	ld (0e008h),a		;8201   ; la linea del avion en el mapa
	ld a,e			;8204
	ld (0e007h),a		;8205   ; la columna del avion en el mapa
	ret			;8208
rueda_por_tierra:
	ld a,(0e045h)		;8209   ; esta repostando
	or a			;820c   ; repostando, no se calla el ruido
	jr nz,rueda_por_tierra_2		;820d
	ld a,(0e055h)		;820f   ; esta en el aeropuerto que tocaba
	or a			;8212   ; ni sonando la musiquilla
	jr nz,rueda_por_tierra_2		;8213
	call silencio_total		;8215   ; los tres volumenes, a cero
rueda_por_tierra_2:
	ld a,(0e008h)		;8218   ; la linea del avion en el mapa
	ld d,a			;821b
	ld a,(0e007h)		;821c   ; la columna del avion en el mapa
	ld e,a			;821f
	ld a,(0e027h)		;8220   ; el mando, en tierra
	cp 001h		;8223   ; adelante
	jr z,al_norte		;8225
	cp 003h		;8227   ; a la derecha
	jr z,al_este		;8229
	cp 005h		;822b   ; atras
	jr z,al_sur		;822d
	cp 007h		;822f   ; a la izquierda
	jr z,al_oeste		;8231
	ret			;8233
mira_si_choca:		; mira el combustible y si el terreno es mas alto que el avion
	ld hl,(0e022h)		;8234   ; el combustible
	ld de,0ffe0h		;8237   ; se ha pasado de cero
	call 00020h		;823a   ; BIOS DCOMPR - Compares HL with DE
	jr c,mira_si_choca_2		;823d
	ld hl,00000h		;823f   ; ni una gota
	ld (0e022h),hl		;8242   ; el combustible
	jp escribe_el_panel		;8245   ; altitud, combustible y luces del viento
mira_si_choca_2:
	ld a,(0e025h)		;8248   ; esta volando
	or a			;824b   ; en tierra no
	ret z			;824c
	ld a,(0e00ah)		;824d   ; la altitud
	dec a			;8250
	cp 0fbh		;8251   ; por debajo de cero
	jp c,terreno_debajo		;8253
	xor a			;8256
	ld (0e00ah),a		;8257   ; la altitud
	call escribe_el_panel		;825a   ; altitud, combustible y luces del viento
terreno_debajo:
	ld a,(0e00ah)		;825d   ; la altitud
	ld b,a			;8260
	push bc			;8261
	ld a,(0e008h)		;8262   ; la linea del avion en el mapa
	ld d,a			;8265
	ld a,(0e007h)		;8266   ; la columna del avion en el mapa
	ld e,a			;8269
	call que_hay_en_el_mapa		;826a   ; el caracter del mapa en la linea D, columna E
	call que_altura_tiene		;826d   ; 0, llano; 1, bosque; 2, ladera del volcan; 3, su cima
	pop bc			;8270
	or a			;8271   ; terreno llano
	jr z,terreno_llano		;8272
	cp 002h		;8274   ; bosque o ladera
	jr c,sobre_el_bosque		;8276
	jr z,sobre_la_ladera		;8278
	jr sobre_el_volcan		;827a
terreno_llano:
	ret			;827c
sobre_el_bosque:
	ld a,b			;827d
	cp 010h		;827e   ; hay que pasar a 16 o mas
	jp c,se_estrella		;8280   ; un avion menos
	ret			;8283
sobre_la_ladera:
	ld a,b			;8284
	cp 033h		;8285   ; a 51 o mas
	jp c,se_estrella		;8287   ; un avion menos
	ret			;828a
sobre_el_volcan:
	ld a,b			;828b
	cp 097h		;828c   ; a 151 o mas
	jp c,se_estrella		;828e   ; un avion menos
	ret			;8291
dibuja_el_avion:		; coloca la pantalla en el mapa y dibuja el avion
	ld a,(0e007h)		;8292   ; la columna del avion en el mapa
	sub 00ch		;8295   ; el avion, en la columna 12
	ld (0e005h),a		;8297   ; la columna del mapa a la izquierda de la pantalla
	ld a,(0e008h)		;829a   ; la linea del avion en el mapa
	sub 008h		;829d   ; y en la linea 8
	ld (0e006h),a		;829f   ; la linea del mapa arriba de la pantalla
	ld a,(0e007h)		;82a2   ; la columna del avion en el mapa
	cp 00ch		;82a5   ; cerca del borde izquierdo
	jr nc,borde_derecho		;82a7
	xor a			;82a9
	ld (0e005h),a		;82aa   ; la columna del mapa a la izquierda de la pantalla
	jr borde_de_arriba		;82ad
borde_derecho:
	cp 02ah		;82af   ; cerca del borde derecho
	jr c,borde_de_arriba		;82b1
	ld a,01eh		;82b3   ; la pantalla ya no se mueve mas
	ld (0e005h),a		;82b5   ; la columna del mapa a la izquierda de la pantalla
borde_de_arriba:
	ld a,(0e008h)		;82b8   ; la linea del avion en el mapa
	cp 008h		;82bb   ; cerca del borde de arriba
	jr nc,borde_de_abajo		;82bd
	xor a			;82bf
	ld (0e006h),a		;82c0   ; la linea del mapa arriba de la pantalla
	jp de_mapa_a_pantalla		;82c3
borde_de_abajo:
	cp 064h		;82c6   ; cerca del borde de abajo
	jr c,de_mapa_a_pantalla		;82c8
	ld a,05ch		;82ca   ; la pantalla ya no se mueve mas
	ld (0e006h),a		;82cc   ; la linea del mapa arriba de la pantalla
de_mapa_a_pantalla:
	ld a,(0e006h)		;82cf   ; la linea del mapa arriba de la pantalla
	ld b,a			;82d2
	ld a,(0e008h)		;82d3   ; la linea del avion en el mapa
	sub b			;82d6
	sla a		;82d7   ; por ocho puntos
	sla a		;82d9
	sla a		;82db
	ld (0e00ch),a		;82dd   ; la linea del avion en la pantalla
	ld a,(0e005h)		;82e0   ; la columna del mapa a la izquierda de la pantalla
	ld c,a			;82e3
	ld a,(0e007h)		;82e4   ; la columna del avion en el mapa
	sub c			;82e7
	sla a		;82e8   ; por ocho: de caracteres a puntos
	sla a		;82ea
	sla a		;82ec
	ld (0e00bh),a		;82ee   ; la columna del avion en la pantalla
	ld a,(0e00ch)		;82f1   ; la linea del avion en la pantalla
	ld d,a			;82f4
	ld a,(0e00bh)		;82f5   ; la columna del avion en la pantalla
	ld e,a			;82f8
	ld a,(0e00ah)		;82f9   ; la altitud
	cp 032h		;82fc   ; por debajo de 50, el dibujo pequeno
	jr c,avion_pequeno		;82fe
	ld a,d			;8300
	sub 004h		;8301   ; los otros dos son mayores: se centran
	ld (0e02ah),a		;8303   ; la linea del dibujo
	ld a,e			;8306
	sub 004h		;8307
	ld (0e029h),a		;8309   ; la columna del dibujo
	ld a,(0e00ah)		;830c   ; la altitud
	cp 096h		;830f   ; por debajo de 150, el mediano
	jr c,avion_mediano		;8311
	ld a,050h		;8313   ; el grande
	ld (0e02dh),a		;8315   ; el tamano del dibujo: 10h, 30h o 50h
	jr pone_el_avion		;8318
avion_mediano:
	ld a,030h		;831a   ; el mediano
	ld (0e02dh),a		;831c   ; el tamano del dibujo: 10h, 30h o 50h
	jr pone_el_avion		;831f
avion_pequeno:
	ld a,d			;8321
	ld (0e02ah),a		;8322   ; la linea del dibujo
	ld a,e			;8325
	ld (0e029h),a		;8326   ; la columna del dibujo
	ld a,010h		;8329   ; el pequeno
	ld (0e02dh),a		;832b   ; el tamano del dibujo: 10h, 30h o 50h
pone_el_avion:
	ld a,(0e025h)		;832e   ; esta volando
	or a			;8331   ; en tierra mira hacia donde se mueve
	jr nz,pone_el_avion_2		;8332
	ld a,(0e028h)		;8334   ; hacia donde mira en tierra
	ld (0e009h),a		;8337   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
pone_el_avion_2:
	ld a,(0e009h)		;833a   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	dec a			;833d
	sla a		;833e   ; cuatro dibujos por direccion
	sla a		;8340
	ld b,a			;8342
	ld a,(0e02dh)		;8343   ; el tamano del dibujo: 10h, 30h o 50h
	add a,b			;8346
	ld (0e02fh),a		;8347   ; el dibujo del avion
	ld a,(0e02ah)		;834a   ; la linea del dibujo
	ld hl,03b00h		;834d
	call 0004dh		;8350   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e029h)		;8353   ; la columna del dibujo
	ld hl,03b01h		;8356
	call 0004dh		;8359   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e02fh)		;835c   ; el dibujo del avion
	ld hl,03b02h		;835f
	call 0004dh		;8362   ; BIOS WRTVRM - Writes data in VRAM
	ld a,009h		;8365   ; rojo claro
	ld hl,03b03h		;8367
	call 0004dh		;836a   ; BIOS WRTVRM - Writes data in VRAM
	ret			;836d
dibuja_la_sombra:		; dibuja la sombra, mas lejos cuanto mas alto
	ld a,(0e00bh)		;836e   ; la columna del avion en la pantalla
	ld b,a			;8371
	ld a,(0e00ah)		;8372   ; la altitud
	srl a		;8375   ; un punto por cada cuatro de altitud
	srl a		;8377
	add a,b			;8379
	ld (0e024h),a		;837a   ; la columna de la sombra
	cp 0b8h		;837d   ; fuera de la pantalla
	jp nc,quita_la_sombra		;837f
	srl a		;8382   ; el caracter del mapa donde cae
	srl a		;8384
	srl a		;8386
	ld e,a			;8388
	ld a,(0e005h)		;8389   ; la columna del mapa a la izquierda de la pantalla
	add a,e			;838c
	ld e,a			;838d
	ld a,(0e00ah)		;838e   ; la altitud
	ld b,a			;8391
	push bc			;8392
	ld a,(0e008h)		;8393   ; la linea del avion en el mapa
	ld d,a			;8396
	call que_hay_en_el_mapa		;8397   ; el caracter del mapa en la linea D, columna E
	call que_altura_tiene		;839a   ; 0, llano; 1, bosque; 2, ladera del volcan; 3, su cima
	pop bc			;839d
	or a			;839e   ; terreno llano
	jr z,sombra_en_el_llano		;839f
	cp 002h		;83a1   ; bosque o ladera
	jr c,sombra_en_el_bosque		;83a3
	jr z,sombra_en_la_ladera		;83a5
	jr sombra_en_el_volcan		;83a7
sombra_en_el_llano:
	jr pone_la_sombra		;83a9
sombra_en_el_bosque:
	srl b		;83ab   ; entre 16
sombra_en_la_ladera:
	srl b		;83ad
sombra_en_el_volcan:
	srl b		;83af
	srl b		;83b1
	ld a,(0e024h)		;83b3   ; la columna de la sombra
	sub b			;83b6   ; sobre lo alto, la sombra cae mas cerca
	ld (0e024h),a		;83b7   ; la columna de la sombra
pone_la_sombra:
	ld a,(0e00ch)		;83ba   ; la linea del avion en la pantalla
	ld hl,03b20h		;83bd
	call 0004dh		;83c0   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e024h)		;83c3   ; la columna de la sombra
	ld hl,03b21h		;83c6
	call 0004dh		;83c9   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e009h)		;83cc   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	dec a			;83cf
	sla a		;83d0
	sla a		;83d2
	ld b,a			;83d4
	ld a,010h		;83d5   ; siempre el dibujo pequeno
	add a,b			;83d7
	ld hl,03b22h		;83d8
	call 0004dh		;83db   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e025h)		;83de   ; negra si vuela; en tierra, transparente
	ld hl,03b23h		;83e1
	call 0004dh		;83e4   ; BIOS WRTVRM - Writes data in VRAM
	ret			;83e7
quita_la_sombra:
	ld a,0d1h		;83e8   ; fuera de la pantalla
	ld hl,03b20h		;83ea
	call 0004dh		;83ed   ; BIOS WRTVRM - Writes data in VRAM
	ret			;83f0
mira_el_boton:		; el boton: despega, aterriza o suelta la bomba
	call barra_o_boton		;83f1   ; la barra o el boton del mando 1
	jr mira_el_boton_2		;83f4
barra_o_boton:		; la barra o el boton del mando 1
	ld a,000h		;83f6   ; la barra
	call 000d8h		;83f8   ; BIOS GTTRIG - Returns current trigger status
	push af			;83fb
	ld a,001h		;83fc   ; el boton
	call 000d8h		;83fe   ; BIOS GTTRIG - Returns current trigger status
	pop bc			;8401
	or b			;8402
	ret			;8403
mira_el_boton_2:
	jp z,mira_el_mando		;8404
	ld a,(0e025h)		;8407   ; esta volando
	or a			;840a   ; en tierra, despega
	jp z,despega		;840b
	ld a,(0e00ah)		;840e   ; la altitud
	cp 006h		;8411   ; solo se aterriza por debajo de seis
	jp nc,suelta_la_bomba		;8413
	xor a			;8416
	ld (0e00ah),a		;8417   ; la altitud
	ld (0e025h),a		;841a   ; esta volando
	ld a,003h		;841d   ; la aguja, en tierra
	ld (0e040h),a		;841f   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	ld a,(0e009h)		;8422   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	and 007h		;8425
	or 001h		;8427   ; en tierra solo mira a cuatro sitios
	ld (0e028h),a		;8429   ; hacia donde mira en tierra
	ld hl,098ebh		;842c   ; ruido aterrizar
	call toca_un_ruido		;842f   ; pone los catorce registros del PSG, del 13 al 0
	call rueda_al_aterrizar		;8432   ; rueda tres caracteres, si va al este o al oeste
	jp mira_el_mando		;8435
suelta_la_bomba:
	ld a,(0db10h)		;8438   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	cp 002h		;843b   ; solo en SHOOTING
	jr nz,mira_el_mando		;843d
	ld a,(0e04fh)		;843f   ; la bomba: FFh, cayendo; otra cosa, la explosion
	or a			;8442   ; todavia cae la anterior
	jr nz,mira_el_mando		;8443
	ld hl,0e007h		;8445   ; la columna del avion en el mapa
	ld de,0e04bh		;8448   ; la columna de la bomba
	ld bc,00004h		;844b   ; columna, linea, rumbo y altitud
	ldir		;844e   ; 4 bytes
	ld a,0ffh		;8450   ; cayendo
	ld (0e04fh),a		;8452   ; la bomba: FFh, cayendo; otra cosa, la explosion
	xor a			;8455
	ld (0e04ah),a		;8456   ; la bomba ha dado en el blanco
	jp mira_el_mando		;8459
despega:
	ld a,(0e058h)		;845c   ; ya puede despegar
	or a			;845f   ; le falta carrera
	jr z,mira_el_mando		;8460
	ld a,001h		;8462
	ld (0e025h),a		;8464   ; esta volando
	ld a,004h		;8467   ; la aguja
	ld (0e040h),a		;8469   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	ld a,006h		;846c   ; ya esta a seis de altitud
	ld (0e00ah),a		;846e   ; la altitud
	ld a,(0e028h)		;8471   ; hacia donde mira en tierra
	ld (0e009h),a		;8474   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e01fh),a		;8477   ; hacia donde se mueve
mira_el_mando:
	ld a,000h		;847a   ; los cursores
	call 000d5h		;847c   ; BIOS GTSTCK - Returns the joystick status
	push af			;847f
	ld a,001h		;8480   ; el mando 1
	call 000d5h		;8482   ; BIOS GTSTCK - Returns the joystick status
	pop bc			;8485
	or b			;8486
	push af			;8487
	xor a			;8488
	ld (0e026h),a		;8489   ; el mando, volando
	ld (0e027h),a		;848c   ; el mando, en tierra
	ld a,(0e025h)		;848f   ; esta volando
	or a			;8492   ; en tierra va aparte
	jp z,mando_en_tierra		;8493
	pop af			;8496
	cp 005h		;8497   ; atras
	jr z,mando_atras		;8499
	cp 001h		;849b   ; adelante
	jr z,mando_adelante		;849d
	cp 003h		;849f   ; a la derecha
	jr z,gira_a_la_derecha		;84a1
	cp 007h		;84a3   ; a la izquierda
	jr z,gira_a_la_izquierda		;84a5
	ld hl,098c1h		;84a7   ; ruido en calma
	call toca_un_ruido		;84aa   ; pone los catorce registros del PSG, del 13 al 0
	ret			;84ad
mando_adelante:
	ld (0e026h),a		;84ae   ; el mando, volando
	ld a,005h		;84b1   ; la aguja, picando
	ld (0e040h),a		;84b3   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	ret			;84b6
mando_atras:
	ld b,a			;84b7
	ld hl,(0e022h)		;84b8   ; el combustible
	ld a,l			;84bb
	or h			;84bc   ; sin combustible
	jr z,sin_combustible		;84bd
	ld a,b			;84bf
	ld (0e026h),a		;84c0   ; el mando, volando
	ld a,001h		;84c3   ; la aguja, subiendo
	ld (0e040h),a		;84c5   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	call apaga_el_motor		;84c8   ; el motor empieza de nuevo
	call ruido_del_motor		;84cb   ; el motor, subiendo
	ret			;84ce
sin_combustible:
	xor a			;84cf
	ld (0e026h),a		;84d0   ; el mando, volando
	call silencio_total		;84d3   ; los tres volumenes, a cero
	ld hl,098c1h		;84d6   ; ruido en calma
	call toca_un_ruido		;84d9   ; pone los catorce registros del PSG, del 13 al 0
	ret			;84dc
gira_a_la_derecha:
	ld (0e026h),a		;84dd   ; el mando, volando
	call apaga_el_motor		;84e0   ; el motor empieza de nuevo
	call ruido_del_giro		;84e3   ; el silbido del giro
	ld a,(0e009h)		;84e6   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	inc a			;84e9
	cp 009h		;84ea   ; pasado el ocho, otra vez el uno
	jr nz,ha_girado		;84ec
	ld a,001h		;84ee   ; norte
	ld (0e009h),a		;84f0   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e01fh),a		;84f3   ; hacia donde se mueve
	ret			;84f6
gira_a_la_izquierda:
	ld (0e026h),a		;84f7   ; el mando, volando
	call apaga_el_motor		;84fa   ; el motor empieza de nuevo
	call ruido_del_giro		;84fd   ; el silbido del giro
	ld a,(0e009h)		;8500   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	dec a			;8503
	cp 000h		;8504   ; por debajo del uno, el ocho
	jr nz,ha_girado		;8506
	ld a,008h		;8508   ; noroeste
	ld (0e009h),a		;850a   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e01fh),a		;850d   ; hacia donde se mueve
	ret			;8510
ha_girado:
	ld (0e009h),a		;8511   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e01fh),a		;8514   ; hacia donde se mueve
	ret			;8517
mando_en_tierra:
	pop af			;8518
	ld (0e027h),a		;8519   ; el mando, en tierra
	push af			;851c
	cp 003h		;851d   ; a la derecha
	jr z,carrera_a_la_derecha		;851f
	cp 007h		;8521   ; a la izquierda
	jr z,carrera_a_la_izquierda		;8523
	xor a			;8525
	ld (0e056h),a		;8526   ; cuanto lleva el mando a la derecha, en tierra
	ld (0e057h),a		;8529   ; cuanto lleva el mando a la izquierda, en tierra
	ld (0e058h),a		;852c   ; ya puede despegar
	jr apunta_el_mando		;852f
carrera_a_la_derecha:
	ld a,(0e056h)		;8531   ; cuanto lleva el mando a la derecha, en tierra
	inc a			;8534
	ld (0e056h),a		;8535   ; cuanto lleva el mando a la derecha, en tierra
	cp 004h		;8538   ; cuatro vueltas seguidas
	jr c,carrera_a_la_derecha_2		;853a
	ld a,001h		;853c   ; ya puede despegar
	ld (0e058h),a		;853e   ; ya puede despegar
carrera_a_la_derecha_2:
	xor a			;8541
	ld (0e057h),a		;8542   ; cuanto lleva el mando a la izquierda, en tierra
	jr apunta_el_mando		;8545
carrera_a_la_izquierda:
	ld a,(0e057h)		;8547   ; cuanto lleva el mando a la izquierda, en tierra
	inc a			;854a
	ld (0e057h),a		;854b   ; cuanto lleva el mando a la izquierda, en tierra
	cp 004h		;854e   ; cuatro vueltas seguidas
	jr c,carrera_a_la_izquierda_2		;8550
	ld a,001h		;8552   ; ya puede despegar
	ld (0e058h),a		;8554   ; ya puede despegar
carrera_a_la_izquierda_2:
	xor a			;8557
	ld (0e056h),a		;8558   ; cuanto lleva el mando a la derecha, en tierra
apunta_el_mando:
	pop af			;855b
	or a			;855c   ; sin tocar nada, mira donde miraba
	ret z			;855d
	ld (0e028h),a		;855e   ; hacia donde mira en tierra
	ret			;8561
rueda_al_aterrizar:		; rueda tres caracteres, si va al este o al oeste
	ld a,(0e008h)		;8562   ; la linea del avion en el mapa
	ld d,a			;8565
	ld a,(0e007h)		;8566   ; la columna del avion en el mapa
	ld e,a			;8569
	ld b,003h		;856a   ; tres
	ld a,(0e009h)		;856c   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	cp 003h		;856f   ; al este
	jr z,rueda_al_este		;8571
	cp 007h		;8573   ; al oeste
	jr z,rueda_al_oeste		;8575
	ret			;8577
rueda_al_este:
	inc e			;8578
	call rueda_un_cuadro		;8579
	djnz rueda_al_este		;857c
	ret			;857e
rueda_al_oeste:
	dec e			;857f
	call rueda_un_cuadro		;8580
	djnz rueda_al_oeste		;8583
	ret			;8585
rueda_un_cuadro:
	ld a,e			;8586
	ld (0e007h),a		;8587   ; la columna del avion en el mapa
	push de			;858a
	push bc			;858b
	call dibuja_el_avion		;858c   ; coloca la pantalla en el mapa y dibuja el avion
	call dibuja_la_sombra		;858f   ; dibuja la sombra, mas lejos cuanto mas alto
	call dibuja_el_punto		;8592   ; dibuja el punto de control, si se ve
	call sube_el_mapa		;8595   ; copia a la pantalla el trozo de mapa que toca
	pop bc			;8598
	pop de			;8599
	push de			;859a
	push bc			;859b
	call mira_lo_que_pisa		;859c   ; en tierra: solo vale pista, pista de hierba o las letras
	ld hl,08000h		;859f   ; 32.768 pasos
rueda_un_cuadro_2:
	dec hl			;85a2   ; solo cuenta
	ld a,l			;85a3
	or h			;85a4
	jr nz,rueda_un_cuadro_2		;85a5
	pop bc			;85a7
	pop de			;85a8
	ret			;85a9
apaga_el_motor:		; el motor empieza de nuevo
	xor a			;85aa
	ld (0e050h),a		;85ab   ; el motor ya suena
	ld (0e051h),a		;85ae   ; el tono del motor
	ld (0e052h),a		;85b1   ; cada cuanto cambia el tono del motor
	ret			;85b4
sube_el_mapa:		; copia a la pantalla el trozo de mapa que toca
	ld a,(0e006h)		;85b5   ; la linea del mapa arriba de la pantalla
	ld h,a			;85b8
	ld e,036h		;85b9   ; 54 caracteres por linea
	call multiplica		;85bb   ; multiplica H por E
	ld a,(0e005h)		;85be   ; la columna del mapa a la izquierda de la pantalla
	ld c,a			;85c1
	ld b,000h		;85c2
	add hl,bc			;85c4
	ld de,0c000h		;85c5   ; el mapa, 54 por 108
	add hl,de			;85c8
	ld de,03800h		;85c9
	ld b,010h		;85cc   ; dieciseis lineas
sube_una_linea:
	push bc			;85ce
	ld bc,00018h		;85cf   ; de 24 caracteres
	push de			;85d2
	push hl			;85d3
	call 0005ch		;85d4   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;85d7
	pop de			;85d8
	ld bc,00036h		;85d9   ; la linea siguiente del mapa
	add hl,bc			;85dc
	ld bc,00020h		;85dd   ; un renglon de la pantalla
	ex de,hl			;85e0
	add hl,bc			;85e1
	ex de,hl			;85e2
	pop bc			;85e3
	djnz sube_una_linea		;85e4
	ret			;85e6
mira_el_borde:		; se sale del mapa: se acabo
	ld a,d			;85e7
	dec a			;85e8
	cp 0fah		;85e9   ; por encima de la primera
	jr nc,fuera_del_mapa		;85eb
	cp 06ah		;85ed   ; por debajo de la ultima
	jr nc,fuera_del_mapa		;85ef
	ld a,e			;85f1
	dec a			;85f2
	cp 0fah		;85f3   ; por la izquierda
	jr nc,fuera_del_mapa		;85f5
	cp 034h		;85f7   ; por la derecha
	jr nc,fuera_del_mapa		;85f9
	ret			;85fb
fuera_del_mapa:
	jp se_sale_del_mapa		;85fc

; ----------------------------------------------------------------------
; DATOS vuelta_de_mas_1: Un RET al que no llega nadie
;   0x85ff..0x8600  (1 bytes)
DATA_vuelta_de_mas_1:
	defb 0c9h	; 85ff

; ======================================================================
; CODIGO 0x8600..0x86c5  (197 bytes)
; ======================================================================


mira_lo_que_pisa:		; en tierra: solo vale pista, pista de hierba o las letras
	ld a,(0e008h)		;8600   ; la linea del avion en el mapa
	ld d,a			;8603
	ld a,(0e007h)		;8604   ; la columna del avion en el mapa
	ld e,a			;8607
	call que_hay_en_el_mapa		;8608   ; el caracter del mapa en la linea D, columna E
	cp 004h		;860b   ; las letras A, C y D
	ret c			;860d
	cp 014h		;860e   ; la B
	ret z			;8610
	cp 059h		;8611   ; pista
	ret z			;8613
	cp 0d6h		;8614   ; pista
	ret z			;8616
	cp 0a8h		;8617   ; lo que hay antes, no vale
	jp c,se_estrella		;8619   ; un avion menos
	cp 0c0h		;861c   ; lo que hay despues, tampoco
	jp nc,se_estrella		;861e   ; un avion menos
	cp 0b5h		;8621   ; pistas y helipuertos
	ret c			;8623
	cp 0bbh		;8624   ; entre medias, edificios
	ret nc			;8626
	jp se_estrella		;8627   ; un avion menos

; ----------------------------------------------------------------------
; ===== EL PANEL =====
; ----------------------------------------------------------------------
escribe_el_panel:		; altitud, combustible y luces del viento
	ld a,(0e025h)		;862a   ; esta volando
	or a			;862d   ; en tierra
	jr z,escribe_el_panel_2		;862e
	ld a,(0e00ah)		;8630   ; la altitud
	or a			;8633   ; volando a altitud cero: se estrella
	jp z,se_estrella		;8634   ; un avion menos
escribe_el_panel_2:
	ld de,03adbh		;8637
	xor a			;863a
	ld h,a			;863b
	ld a,(0e00ah)		;863c   ; la altitud
	ld l,a			;863f
	call escribe_tres_cifras		;8640   ; escribe HL en tres cifras
	ld hl,(0e022h)		;8643   ; el combustible
	ld de,03a72h		;8646
	call escribe_cuatro_cifras		;8649   ; escribe HL en cuatro cifras
	ld a,005h		;864c   ; la luz roja, apagada
	call pone_la_luz_roja		;864e   ; pone la luz roja
	ld a,007h		;8651   ; la amarilla, apagada
	call pone_la_luz_amarilla		;8653   ; pone la luz amarilla
	ld a,008h		;8656   ; la verde, apagada
	call pone_la_luz_verde		;8658   ; pone la luz verde
	ld a,(0e042h)		;865b   ; cada cuanto cambian las luces
	dec a			;865e
	ld (0e042h),a		;865f   ; cada cuanto cambian las luces
	jp nz,escribe_la_prueba		;8662
	ld a,003h		;8665   ; una de cada tres vueltas
	ld (0e042h),a		;8667   ; cada cuanto cambian las luces
	ld a,(0e021h)		;866a   ; el viento: 1 hunde, 2 en calma, 3 empuja
	cp 002h		;866d   ; en calma
	push af			;866f
	call c,luz_amarilla		;8670   ; el viento hunde
	pop af			;8673
	push af			;8674
	call z,luz_verde		;8675   ; calma
	pop af			;8678
	jp z,escribe_la_prueba		;8679
	call nc,luz_roja		;867c   ; el viento empuja
	jp escribe_la_prueba		;867f
luz_roja:		; el viento empuja
	ld a,061h		;8682   ; encendida
pone_la_luz_roja:		; pone la luz roja
	ld hl,03a22h		;8684
	call 0004dh		;8687   ; BIOS WRTVRM - Writes data in VRAM
	ret			;868a
luz_amarilla:		; el viento hunde
	ld a,062h		;868b   ; encendida
pone_la_luz_amarilla:		; pone la luz amarilla
	ld hl,03a24h		;868d
	call 0004dh		;8690   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8693
luz_verde:		; calma
	ld a,063h		;8694   ; encendida
pone_la_luz_verde:		; pone la luz verde
	ld hl,03a26h		;8696
	call 0004dh		;8699   ; BIOS WRTVRM - Writes data in VRAM
	ret			;869c
escribe_la_prueba:
	ld a,(0db10h)		;869d   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	ld h,a			;86a0
	ld e,005h		;86a1   ; cinco letras por prueba
	call multiplica		;86a3   ; multiplica H por E
	push hl			;86a6
	ld hl,086cbh		;86a7   ; letras de las pruebas
	pop de			;86aa
	add hl,de			;86ab   ; el que toca
	ld bc,00005h		;86ac
	ld de,03ad0h		;86af
	call 0005ch		;86b2   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;86b5
escribe_la_que_falta:		; escribe cuantos faltan
	ld d,000h		;86b6   ; A, en DE
	ld e,a			;86b8
	ld hl,086c5h		;86b9   ; cifras del letrero
	add hl,de			;86bc   ; el que toca
	ld a,(hl)			;86bd
	ld hl,03ad5h		;86be
	call 0004dh		;86c1   ; BIOS WRTVRM - Writes data in VRAM
	ret			;86c4

; ----------------------------------------------------------------------
; DATOS cifras_del_letrero: Del 0 al 5, en negro sobre gris
;   0x86c5..0x86cb  (6 bytes)
DATA_cifras_del_letrero:
	defb 0aeh,0afh,0b0h,0b1h,0b2h,0b3h	; 86c5

; ----------------------------------------------------------------------
; DATOS letras_de_las_pruebas: Cuatro letreros de cinco: C-POINT, AIRPORT,
;   POINT y nada
;   0x86cb..0x86df  (20 bytes)
DATA_letras_de_las_pruebas:
	defb 095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh,0a0h,0a1h,0a2h,0a3h,057h	; 86cb  ...............W
	defb 057h,057h,057h,057h	; 86db

; ======================================================================
; CODIGO 0x86df..0x8701  (34 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PREPARAR LA PANTALLA =====
; ----------------------------------------------------------------------
prepara_la_maquina:		; prepara el VDP, el sonido y la interrupcion
	call pone_los_registros_del_vdp		;86df   ; pone los ocho registros del VDP
	call apaga_la_pantalla		;86e2   ; apaga la pantalla
	call prepara_el_sonido		;86e5   ; prepara el PSG y el gancho de la interrupcion
	call enciende_la_pantalla		;86e8   ; enciende la pantalla
	ei			;86eb
	ret			;86ec
pone_los_registros_del_vdp:		; pone los ocho registros del VDP
	ld c,080h		;86ed   ; del registro 0
	ld hl,08701h		;86ef   ; registros del vdp
pone_un_registro:
	ld a,(hl)			;86f2
	ld b,a			;86f3
	push bc			;86f4
	call 00047h		;86f5   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;86f8
	inc c			;86f9
	inc hl			;86fa
	ld a,088h		;86fb   ; al 7
	cp c			;86fd
	jr nz,pone_un_registro		;86fe
	ret			;8700

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Los ocho registros del VDP, de R0 a R7: SCREEN 2
;   con sprites de 16 por 16
;   0x8701..0x8709  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,0e2h,00eh,0ffh,003h,076h,003h,00eh	; 8701  .....v..

; ======================================================================
; CODIGO 0x8709..0x8aad  (932 bytes)
; ======================================================================


sube_todos_los_dibujos:
	call apaga_la_pantalla		;8709   ; apaga la pantalla
	call borra_los_dibujos		;870c   ; borra dibujos y colores de los tres tercios
	call quita_los_sprites		;870f   ; quita todos los sprites
	ld b,002h		;8712   ; los dos tercios de arriba, iguales
	ld de,00000h		;8714
sube_el_terreno:
	push bc			;8717
	ld hl,0a53eh		;8718
	ld bc,00800h		;871b   ; 256 caracteres
	push de			;871e
	call 0005ch		;871f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;8722
	ld de,00800h		;8723
	add hl,de			;8726
	ex de,hl			;8727
	pop bc			;8728
	djnz sube_el_terreno		;8729
	ld de,01000h		;872b   ; el tercio de abajo
	ld hl,0b403h		;872e
	ld bc,00800h		;8731   ; 2 KB, y el panel solo llena 1.504
	call 0005ch		;8734   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,01800h		;8737
	ld bc,007f8h		;873a
	xor a			;873d
	call 00056h		;873e   ; BIOS FILVRM - Fills VRAM with value
	ld hl,09151h		;8741   ; sprites pequenos
	ld de,01800h		;8744
	ld b,00ch		;8747   ; doce sprites de ocho bytes
sube_los_sprites_pequenos:
	push bc			;8749
	push hl			;874a
	push de			;874b
	ld bc,00008h		;874c
	call 0005ch		;874f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;8752
	ld hl,00020h		;8753   ; cada uno en su hueco de 32
	add hl,de			;8756
	ld d,h			;8757
	ld e,l			;8758
	pop hl			;8759
	ld bc,00008h		;875a
	add hl,bc			;875d
	pop bc			;875e
	djnz sube_los_sprites_pequenos		;875f
	ld bc,00800h		;8761   ; 2 KB, aunque el avion solo ocupa 512
	call 0005ch		;8764   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call sube_todos_los_colores		;8767   ; sube los colores
	jp portada		;876a

; ----------------------------------------------------------------------
; ===== PERDER Y PASAR DE PRUEBA =====
; ----------------------------------------------------------------------
pierde_un_avion:		; un avion menos
	ld b,002h		;876d
	call espera_larga		;876f   ; espera B veces 65.536 pasos
	ld a,(0db12h)		;8772   ; los aviones que quedan
	dec a			;8775
	ld (0db12h),a		;8776   ; los aviones que quedan
	or a			;8779   ; todavia quedan
	jp nz,empieza_la_prueba		;877a
	call pantalla_de_los_puntos		;877d   ; ensena los tiempos y los puntos de las cuatro pruebas
	jp inicio		;8780   ; vuelve a la portada
prueba_superada:		; ensena los puntos y pasa a la prueba siguiente
	inc sp			;8783   ; fuera la vuelta que quedaba pendiente
	inc sp			;8784
	call toca_la_de_superada		;8785   ; toca la musica de prueba superada y espera
	call pantalla_de_los_puntos		;8788   ; ensena los tiempos y los puntos de las cuatro pruebas
	ld a,(0db10h)		;878b   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	inc a			;878e
	ld (0db10h),a		;878f   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	cp 004h		;8792   ; las cuatro
	jp nz,empieza_la_prueba		;8794
	ld b,002h		;8797
	call espera_larga		;8799   ; espera B veces 65.536 pasos
	jp inicio		;879c   ; vuelve a la portada
portada:
	call borra_la_partida		;879f   ; borra la partida
	call borra_la_prueba		;87a2   ; borra las variables de la prueba
	ld a,063h		;87a5   ; puntos azules
	ld hl,03800h		;87a7
	ld bc,00200h		;87aa   ; los dos tercios de arriba
	call 00056h		;87ad   ; BIOS FILVRM - Fills VRAM with value
	call escribe_el_titulo		;87b0   ; escribe GLIDER en puntos rojos
	call enciende_la_pantalla		;87b3   ; enciende la pantalla
	call quita_los_sprites		;87b6   ; quita todos los sprites
	ld a,007h		;87b9   ; las tres voces
	call calla_voces		;87bb   ; calla las voces del numero A
	ld hl,0be5eh		;87be
	ld de,0bebah		;87c1
	ld bc,0bf16h		;87c4
	ld (0e0a0h),hl		;87c7   ; la musica de la voz A
	ld (0e0c0h),de		;87ca   ; la musica de la voz B
	ld (0e0e0h),bc		;87ce   ; la musica de la voz C
	ld hl,0e0a0h		;87d2   ; la musica de la voz A
	ld de,0e0c0h		;87d5   ; la musica de la voz B
	ld bc,0e0e0h		;87d8   ; la musica de la voz C
	ld a,007h		;87db   ; las tres voces
	call pone_voces		;87dd   ; pone musica en las voces del numero A
espera_a_empezar:
	call barra_o_boton		;87e0   ; la barra o el boton del mando 1
	jr z,espera_a_empezar		;87e3
	ld a,007h		;87e5   ; las tres voces
	call calla_voces		;87e7   ; calla las voces del numero A
	ld a,004h		;87ea   ; cuatro aviones
	ld (0db12h),a		;87ec   ; los aviones que quedan
	call pantalla_lisa		;87ef   ; pone la pantalla en gris
	ld hl,08adfh		;87f2   ; letras game start
	call escribe_once_letras		;87f5   ; escribe once letras en medio
	jr empieza_la_partida		;87f8
pantalla_lisa:		; pone la pantalla en gris
	ld hl,03800h		;87fa
	ld bc,00200h		;87fd
	ld a,059h		;8800   ; gris, arriba
	call 00056h		;8802   ; BIOS FILVRM - Fills VRAM with value
	ld hl,03a00h		;8805
	ld bc,00100h		;8808
	ld a,057h		;880b   ; gris, abajo
	call 00056h		;880d   ; BIOS FILVRM - Fills VRAM with value
	ret			;8810
escribe_once_letras:		; escribe once letras en medio
	ld de,0396bh		;8811
	ld bc,0000bh		;8814
	call 0005ch		;8817   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;881a
empieza_la_partida:
	call quita_los_sprites		;881b   ; quita todos los sprites
	call enciende_la_pantalla		;881e   ; enciende la pantalla
	ld b,005h		;8821
	call espera_larga		;8823   ; espera B veces 65.536 pasos
empieza_la_prueba:
	call pantalla_lisa		;8826   ; pone la pantalla en gris
	ld a,(0db10h)		;8829   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	ld h,a			;882c
	ld e,00bh		;882d   ; once letras por prueba
	call multiplica		;882f   ; multiplica H por E
	push hl			;8832
	ld hl,08aeah		;8833   ; letras point check
	pop de			;8836
	add hl,de			;8837   ; el que toca
	call escribe_once_letras		;8838   ; escribe once letras en medio
	call quita_los_sprites		;883b   ; quita todos los sprites
	ld b,003h		;883e
	call espera_larga		;8840   ; espera B veces 65.536 pasos
	call dibuja_el_panel		;8843   ; dibuja los cuatro trozos del panel
	call dibuja_los_que_quedan		;8846   ; un avion pequeno por cada uno de repuesto
	jp coloca_todo		;8849
dibuja_el_panel:		; dibuja los cuatro trozos del panel
	ld hl,08b16h		;884c   ; panel 1
	ld de,03a00h		;884f
	call dibuja_ocho_por_ocho		;8852   ; dibuja un trozo de ocho por ocho caracteres
	ld hl,08b56h		;8855   ; panel 2
	ld de,03a08h		;8858
	call dibuja_ocho_por_ocho		;885b   ; dibuja un trozo de ocho por ocho caracteres
	ld hl,08b96h		;885e   ; panel 3
	ld de,03a10h		;8861
	call dibuja_ocho_por_ocho		;8864   ; dibuja un trozo de ocho por ocho caracteres
	ld hl,08bd6h		;8867   ; panel 4
	ld de,03a18h		;886a
	call dibuja_ocho_por_ocho		;886d   ; dibuja un trozo de ocho por ocho caracteres
	ret			;8870
dibuja_ocho_por_ocho:		; dibuja un trozo de ocho por ocho caracteres
	ld b,008h		;8871   ; ocho filas
dibuja_ocho_por_ocho_2:
	push bc			;8873
	ld bc,00008h		;8874
	push de			;8877
	push hl			;8878
	call 0005ch		;8879   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;887c
	pop de			;887d
	ld bc,00008h		;887e
	add hl,bc			;8881
	ld bc,00020h		;8882   ; un renglon de la pantalla
	ex de,hl			;8885
	add hl,bc			;8886
	ex de,hl			;8887
	pop bc			;8888
	djnz dibuja_ocho_por_ocho_2		;8889
	ret			;888b
coloca_todo:
	ld hl,08c16h		;888c   ; mapa pequeno 1
	ld de,03818h		;888f   ; a la derecha, arriba
	call dibuja_ocho_por_ocho		;8892   ; dibuja un trozo de ocho por ocho caracteres
	ld hl,08c56h		;8895   ; mapa pequeno 2
	ld de,03918h		;8898   ; y debajo
	call dibuja_ocho_por_ocho		;889b   ; dibuja un trozo de ocho por ocho caracteres
	call borra_la_prueba		;889e   ; borra las variables de la prueba
	ld a,001h		;88a1   ; norte
	ld (0e020h),a		;88a3   ; de donde sopla el viento, de 1 a 8
	ld (0e009h),a		;88a6   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	ld (0e028h),a		;88a9   ; hacia donde mira en tierra
	ld (0e004h),a		;88ac   ; el ultimo numero al azar
	ld (0e01fh),a		;88af   ; hacia donde se mueve
	ld (0e00eh),a		;88b2   ; cada cuanto cambia el viento
	ld (0e032h),a		;88b5   ; por donde hay que cruzar el punto de control
	ld (0e037h),a		;88b8   ; los puntos de control que faltan
	ld a,002h		;88bb   ; en calma
	ld (0e021h),a		;88bd   ; el viento: 1 hunde, 2 en calma, 3 empuja
	ld (0e00fh),a		;88c0   ; cada cuanto pierde altura
	ld a,003h		;88c3   ; en tierra
	ld (0e040h),a		;88c5   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	ld (0e042h),a		;88c8   ; cada cuanto cambian las luces
	ld (0e043h),a		;88cb   ; cada cuanto cambia el aviso
	ld a,015h		;88ce   ; columna 21
	ld (0e007h),a		;88d0   ; la columna del avion en el mapa
	ld a,019h		;88d3   ; linea 25: el helipuerto de la isla grande
	ld (0e008h),a		;88d5   ; la linea del avion en el mapa
	ld a,045h		;88d8   ; el primer punto de control, en la linea 69
	ld (0e031h),a		;88da   ; la linea del punto de control
	ld a,015h		;88dd   ; columna 21
	ld (0e030h),a		;88df   ; la columna del punto de control
	call azar		;88e2   ; un numero al azar, de 0 a 15
	srl a		;88e5   ; del 0 al 7
	ld (0e033h),a		;88e7   ; cual de los nueve sitios toca
	ld hl,00bb8h		;88ea   ; 3.000 de combustible
	ld (0e022h),hl		;88ed   ; el combustible
	call borra_el_mapa		;88f0   ; borra el mapa
	call monta_el_mapa		;88f3   ; monta el mapa entero con bloques de seis por seis
	call enciende_la_pantalla		;88f6   ; enciende la pantalla
	jp sigue_la_vuelta		;88f9
pantalla_de_los_puntos:		; ensena los tiempos y los puntos de las cuatro pruebas
	call pantalla_lisa		;88fc   ; pone la pantalla en gris
	call quita_los_sprites		;88ff   ; quita todos los sprites
	call escribe_los_resultados		;8902   ; escribe tiempos y puntos en la pantalla de resultados
	ld hl,08aadh		;8905   ; letras score
	ld de,038aeh		;8908
	ld bc,00005h		;890b
	call 0005ch		;890e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld b,004h		;8911   ; cuatro pruebas
	ld hl,08ab6h		;8913   ; letras round
	ld de,039a3h		;8916
pantalla_de_los_puntos_2:
	push bc			;8919
	ld bc,00005h		;891a
	push hl			;891d
	push de			;891e
	call 0005ch		;891f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;8922
	pop hl			;8923
	ld bc,00007h		;8924   ; siete columnas mas alla
	ex de,hl			;8927
	add hl,bc			;8928
	ex de,hl			;8929
	pop bc			;892a
	djnz pantalla_de_los_puntos_2		;892b
	ld hl,08ab2h		;892d   ; letras abcd
	ld de,03965h		;8930
	ld b,004h		;8933   ; A, B, C y D
pantalla_de_los_puntos_3:
	push bc			;8935
	ld a,(hl)			;8936
	push hl			;8937
	push de			;8938
	ex de,hl			;8939
	call 0004dh		;893a   ; BIOS WRTVRM - Writes data in VRAM
	pop de			;893d
	ld bc,00007h		;893e   ; siete columnas mas alla
	ex de,hl			;8941
	add hl,bc			;8942
	ex de,hl			;8943
	pop hl			;8944
	inc hl			;8945
	pop bc			;8946
	djnz pantalla_de_los_puntos_3		;8947
	ld a,0b8h		;8949   ; los dos puntos del reloj
	ld hl,03a25h		;894b
	ld b,004h		;894e   ; cuatro
pantalla_de_los_puntos_4:
	push bc			;8950
	push af			;8951
	push hl			;8952
	call 0004dh		;8953   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;8956
	pop af			;8957
	ld bc,00007h		;8958   ; siete columnas mas alla
	add hl,bc			;895b
	pop bc			;895c
	djnz pantalla_de_los_puntos_4		;895d
	ld b,009h		;895f
	call espera_larga		;8961   ; espera B veces 65.536 pasos
	ret			;8964
sube_todos_los_colores:		; sube los colores
	ld de,02000h		;8965   ; el primer tercio
	ld hl,0ad3eh		;8968
	call colores_del_terreno_a_la_vram		;896b
	ld de,02800h		;896e   ; el segundo, igual
	ld hl,0ad3eh		;8971
	call colores_del_terreno_a_la_vram		;8974
	ld de,03000h		;8977   ; el panel
	ld hl,0b9e3h		;897a
	call colores_del_panel_a_la_vram		;897d
	ret			;8980
colores_del_terreno_a_la_vram:
	push de			;8981
	ld b,02dh		;8982   ; 45 caracteres de un solo color
	call colores_lisos_a_la_vram		;8984   ; un color entero por caracter
	pop de			;8987
	ld hl,00168h		;8988   ; 45 por ocho
	add hl,de			;898b
	ex de,hl			;898c
	ld hl,0ad6bh		;898d
	ld bc,00698h		;8990
	call 0005ch		;8993   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;8996
colores_del_panel_a_la_vram:
	ld bc,00448h		;8997   ; 137 caracteres
	push bc			;899a
	push de			;899b
	push hl			;899c
	call 0005ch		;899d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;89a0
	pop de			;89a1
	pop bc			;89a2
	add hl,bc			;89a3
	ex de,hl			;89a4
	add hl,bc			;89a5
	ex de,hl			;89a6
	ld bc,0002eh		;89a7   ; y 46 de un solo color
	call colores_lisos_a_la_vram		;89aa   ; un color entero por caracter
	ret			;89ad
colores_lisos_a_la_vram:		; un color entero por caracter
	push bc			;89ae
	push hl			;89af
	push de			;89b0
	ex de,hl			;89b1
	ld a,(de)			;89b2
	ld bc,00008h		;89b3   ; las ocho lineas iguales
	call 00056h		;89b6   ; BIOS FILVRM - Fills VRAM with value
	pop de			;89b9
	ld hl,00008h		;89ba   ; el caracter siguiente
	add hl,de			;89bd
	ex de,hl			;89be
	pop hl			;89bf
	inc hl			;89c0
	pop bc			;89c1
	djnz colores_lisos_a_la_vram		;89c2
	ret			;89c4
dibuja_los_que_quedan:		; un avion pequeno por cada uno de repuesto
	ld a,(0db12h)		;89c5   ; los aviones que quedan
	dec a			;89c8   ; el que se esta usando no cuenta
	jp z,no_queda_ninguno		;89c9
	ld b,a			;89cc
	ld d,000h		;89cd
	ld e,0c3h		;89cf   ; columna 195
	ld hl,03b70h		;89d1
dibuja_los_que_quedan_2:
	push bc			;89d4
	push de			;89d5
	ld a,d			;89d6
	push hl			;89d7
	call 0004dh		;89d8   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;89db
	pop de			;89dc
	push de			;89dd
	ld a,e			;89de
	inc hl			;89df
	push hl			;89e0
	call 0004dh		;89e1   ; BIOS WRTVRM - Writes data in VRAM
	ld a,010h		;89e4   ; el dibujo pequeno
	pop hl			;89e6
	inc hl			;89e7
	push hl			;89e8
	call 0004dh		;89e9   ; BIOS WRTVRM - Writes data in VRAM
	ld a,006h		;89ec   ; rojo
	pop hl			;89ee
	inc hl			;89ef
	push hl			;89f0
	call 0004dh		;89f1   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;89f4
	inc hl			;89f5
	pop de			;89f6
	ld a,00ch		;89f7   ; doce puntos mas alla
	add a,e			;89f9
	ld e,a			;89fa
	pop bc			;89fb
	djnz dibuja_los_que_quedan_2		;89fc
	ret			;89fe
no_queda_ninguno:
	ld a,0d1h		;89ff   ; fuera de la pantalla
	ld hl,03b70h		;8a01
	call 0004dh		;8a04   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8a07
escribe_el_titulo:		; escribe GLIDER en puntos rojos
	ld de,08abbh		;8a08   ; titulo
	ld hl,03880h		;8a0b
	ld b,024h		;8a0e   ; 36 bytes
escribe_el_titulo_2:
	ld a,(de)			;8a10
	push bc			;8a11
	ld b,008h		;8a12   ; ocho puntos
escribe_el_titulo_3:
	push bc			;8a14
	rlca			;8a15   ; los bits altos, abajo
	push af			;8a16
	jr c,punto_rojo		;8a17
	ld a,063h		;8a19   ; azul
	jr pone_el_punto		;8a1b
punto_rojo:
	ld a,061h		;8a1d   ; rojo
pone_el_punto:
	push hl			;8a1f
	push de			;8a20
	call 0004dh		;8a21   ; BIOS WRTVRM - Writes data in VRAM
	pop de			;8a24
	pop hl			;8a25
	inc hl			;8a26
	pop af			;8a27
	pop bc			;8a28
	djnz escribe_el_titulo_3		;8a29
	inc de			;8a2b
	pop bc			;8a2c
	djnz escribe_el_titulo_2		;8a2d
	call dibuja_el_panel		;8a2f   ; dibuja los cuatro trozos del panel
	ret			;8a32
apaga_la_pantalla:		; apaga la pantalla
	ld c,081h		;8a33   ; el registro 1
	ld a,082h		;8a35   ; apagada
	ld b,a			;8a37
	jp 00047h		;8a38   ; BIOS WRTVDP - Writes data in the VDP-register
enciende_la_pantalla:		; enciende la pantalla
	ld c,081h		;8a3b   ; el registro 1
	ld a,0e2h		;8a3d   ; encendida, con sprites de 16 por 16
	ld b,a			;8a3f
	jp 00047h		;8a40   ; BIOS WRTVDP - Writes data in the VDP-register
toca_la_de_superada:		; toca la musica de prueba superada y espera
	ld a,007h		;8a43   ; las tres voces
	call calla_voces		;8a45   ; calla las voces del numero A
	ld hl,0bf7bh		;8a48
	ld de,0bf9bh		;8a4b
	ld bc,0bfbbh		;8a4e
	ld (0e0a0h),hl		;8a51   ; la musica de la voz A
	ld (0e0c0h),de		;8a54   ; la musica de la voz B
	ld (0e0e0h),bc		;8a58   ; la musica de la voz C
	ld hl,0e0a0h		;8a5c   ; la musica de la voz A
	ld de,0e0c0h		;8a5f   ; la musica de la voz B
	ld bc,0e0e0h		;8a62   ; la musica de la voz C
	ld a,007h		;8a65   ; las tres voces
	call pone_voces		;8a67   ; pone musica en las voces del numero A
espera_a_que_acabe:
	call voces_que_suenan		;8a6a   ; que voces siguen sonando
	bit 1,a		;8a6d   ; la voz B
	jr nz,espera_a_que_acabe		;8a6f
	ret			;8a71
espera_larga:		; espera B veces 65.536 pasos
	ld hl,00000h		;8a72
espera_larga_2:
	dec hl			;8a75   ; solo cuenta
	ld a,l			;8a76
	or h			;8a77
	jr nz,espera_larga_2		;8a78
	djnz espera_larga		;8a7a
	ret			;8a7c
borra_el_mapa:		; borra el mapa
	ld hl,0c000h		;8a7d   ; el mapa, 54 por 108
	ld de,0c001h		;8a80   ; el mapa, 54 por 108 caracteres
	ld bc,016c9h		;8a83
	xor a			;8a86
	ld (0c000h),a		;8a87   ; el mapa, 54 por 108 caracteres
	ldir		;8a8a   ; 5833 bytes
	ret			;8a8c
borra_la_partida:		; borra la partida
	ld hl,0db00h		;8a8d
	ld de,0db01h		;8a90
	ld bc,00080h		;8a93
	xor a			;8a96   ; a cero
	ld (0db00h),a		;8a97
	ldir		;8a9a   ; 128 bytes
	ret			;8a9c
borra_la_prueba:		; borra las variables de la prueba
	ld hl,0e000h		;8a9d   ; cuenta de diez: lo que dura una vuelta
	ld de,0e001h		;8aa0
	ld bc,002ffh		;8aa3
	xor a			;8aa6
	ld (0e000h),a		;8aa7   ; cuenta de diez: lo que dura una vuelta
	ldir		;8aaa   ; 767 bytes
	ret			;8aac

; ----------------------------------------------------------------------
; DATOS letras_score: SCORE
;   0x8aad..0x8ab2  (5 bytes)
DATA_letras_score:
	defb 00fh,001h,00ch,00eh,003h	; 8aad

; ----------------------------------------------------------------------
; DATOS letras_abcd: A, B, C y D
;   0x8ab2..0x8ab6  (4 bytes)
DATA_letras_abcd:
	defb 000h,014h,001h,002h	; 8ab2

; ----------------------------------------------------------------------
; DATOS letras_round: ROUND
;   0x8ab6..0x8abb  (5 bytes)
DATA_letras_round:
	defb 00eh,00ch,011h,00bh,002h	; 8ab6

; ----------------------------------------------------------------------
; DATOS titulo: GLIDER en puntos: nueve filas de 32
;   0x8abb..0x8adf  (36 bytes)
DATA_titulo:
	defb 00ch,085h,0cfh,070h,012h,085h,028h,048h,012h,085h,028h,048h,010h,085h,028h,048h	; 8abb  ...p..(H..(H..(H
	defb 010h,085h,02eh,070h,016h,085h,028h,050h,012h,085h,028h,050h,012h,085h,028h,048h	; 8acb  ...p..(P..(P..(H
	defb 00ch,0f5h,0cfh,048h	; 8adb

; ----------------------------------------------------------------------
; DATOS letras_game_start: GAME START
;   0x8adf..0x8aea  (11 bytes)
DATA_letras_game_start:
	defb 005h,000h,00ah,003h,059h,00fh,010h,000h,00eh,010h,059h	; 8adf  ....Y.....Y

; ----------------------------------------------------------------------
; DATOS letras_point_check: POINT CHECK
;   0x8aea..0x8af5  (11 bytes)
DATA_letras_point_check:
	defb 00dh,00ch,007h,00bh,010h,059h,001h,006h,003h,001h,008h	; 8aea  .....Y.....

; ----------------------------------------------------------------------
; DATOS letras_landing: LANDING
;   0x8af5..0x8b00  (11 bytes)
DATA_letras_landing:
	defb 059h,059h,009h,000h,00bh,002h,007h,00bh,005h,059h,059h	; 8af5  YY.......YY

; ----------------------------------------------------------------------
; DATOS letras_shooting: SHOOTING
;   0x8b00..0x8b0b  (11 bytes)
DATA_letras_shooting:
	defb 059h,00fh,006h,00ch,00ch,010h,007h,00bh,005h,059h,059h	; 8b00  Y........YY

; ----------------------------------------------------------------------
; DATOS letras_flying_time: FLYING TIME
;   0x8b0b..0x8b16  (11 bytes)
DATA_letras_flying_time:
	defb 004h,009h,013h,007h,00bh,005h,059h,010h,007h,00ah,003h	; 8b0b  ......Y....

; ----------------------------------------------------------------------
; DATOS panel_1: El panel, 8 por 8 caracteres: luces y brujula
;   0x8b16..0x8b56  (64 bytes)
DATA_panel_1:
	defb 000h,026h,001h,002h,001h,002h,001h,003h,00bh,004h,005h,006h,007h,006h,008h,009h	; 8b16  .&..............
	defb 00bh,011h,00ch,00dh,00eh,00fh,010h,011h,00bh,011h,012h,013h,00ah,014h,015h,011h	; 8b26  ................
	defb 00bh,011h,016h,00ah,00ah,00ah,017h,011h,00bh,011h,018h,019h,00ah,01ah,01bh,011h	; 8b36  ................
	defb 00bh,011h,01ch,01dh,01eh,01fh,020h,011h,021h,022h,022h,022h,022h,022h,023h,024h	; 8b46  ...... .!"""""#$

; ----------------------------------------------------------------------
; DATOS panel_2: El variometro
;   0x8b56..0x8b96  (64 bytes)
DATA_panel_2:
	defb 026h,026h,026h,026h,026h,026h,026h,026h,027h,028h,029h,02ah,02bh,02ch,011h,02dh	; 8b56  &&&&&&&&'()*+,.-
	defb 02eh,02fh,00ah,00ah,00ah,030h,011h,011h,031h,00ah,00ah,032h,033h,034h,011h,035h	; 8b66  ./...0..1..234.5
	defb 036h,048h,00ah,037h,038h,039h,011h,03ah,03bh,03ch,00ah,00ah,00ah,03dh,03eh,03fh	; 8b76  6H.789.:;<...=>?
	defb 040h,041h,042h,043h,044h,045h,046h,047h,025h,022h,022h,022h,022h,022h,049h,04ah	; 8b86  @ABCDEFG%"""""IJ

; ----------------------------------------------------------------------
; DATOS panel_3: El reloj, el combustible y el letrero
;   0x8b96..0x8bd6  (64 bytes)
DATA_panel_3:
	defb 04bh,04ch,04ch,04ch,04ch,04ch,04dh,04eh,04fh,089h,089h,094h,089h,089h,050h,051h	; 8b96  KLLLLLMNO.....PQ
	defb 052h,053h,053h,053h,053h,053h,054h,051h,04fh,089h,089h,089h,089h,089h,050h,051h	; 8ba6  RSSSSSTQO.....PQ
	defb 055h,056h,056h,056h,056h,056h,054h,051h,057h,057h,057h,057h,057h,057h,050h,051h	; 8bb6  UVVVVVTQWWWWWWPQ
	defb 057h,057h,057h,057h,057h,057h,050h,05bh,05ch,05ch,05ch,05ch,05ch,05ch,05dh,022h	; 8bc6  WWWWWWP[\\\\\\]"

; ----------------------------------------------------------------------
; DATOS panel_4: La rejilla de la altitud
;   0x8bd6..0x8c16  (64 bytes)
DATA_panel_4:
	defb 00ah,058h,058h,058h,058h,058h,05ah,00ah,00ah,058h,058h,058h,058h,058h,0bah,00ah	; 8bd6  .XXXXXZ..XXXXX..
	defb 00ah,058h,058h,058h,058h,058h,0bah,00ah,00ah,058h,058h,058h,058h,058h,0bah,00ah	; 8be6  .XXXXX...XXXXX..
	defb 00ah,059h,059h,059h,059h,059h,0bbh,00ah,026h,04bh,04ch,04ch,04ch,04ch,04dh,04eh	; 8bf6  .YYYYY..&KLLLLMN
	defb 060h,04fh,089h,089h,089h,089h,050h,051h,022h,04ah,05eh,05eh,05eh,05eh,05dh,05fh	; 8c06  `O....PQ"J^^^^]_

; ----------------------------------------------------------------------
; DATOS mapa_pequeno_1: El contorno de la isla grande
;   0x8c16..0x8c56  (64 bytes)
DATA_mapa_pequeno_1:
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; 8c16  ................
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,015h,022h,021h,0fah,0fah,0fah	; 8c26  ..........."!...
	defb 0fah,0fah,016h,0fah,0fah,020h,0fah,0fah,0fah,0fah,017h,0fah,0fah,0fah,01fh,0fah	; 8c36  ..... ..........
	defb 0fah,0fah,018h,0fah,0fah,01eh,0fah,0fah,0fah,0fah,019h,0fah,0fah,0fah,01dh,0fah	; 8c46  ................

; ----------------------------------------------------------------------
; DATOS mapa_pequeno_2: Y el de las otras dos
;   0x8c56..0x8c96  (64 bytes)
DATA_mapa_pequeno_2:
	defb 0fah,0fah,01ah,01bh,01bh,01bh,01ch,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; 8c56  ................
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,023h,028h,0fah,0fah,0fah,0fah,0fah	; 8c66  .........#(.....
	defb 0fah,024h,027h,0fah,0fah,0fah,0fah,0fah,0fah,025h,026h,0fah,029h,02ch,0fah,0fah	; 8c76  .$'......%&.),..
	defb 0fah,0fah,0fah,0fah,02ah,02bh,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; 8c86  ....*+..........

; ======================================================================
; CODIGO 0x8c96..0x8d90  (250 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA BOMBA =====
; ----------------------------------------------------------------------
cae_la_bomba:		; cae cinco de altitud y avanza un caracter por vuelta
	ld a,(0e04fh)		;8c96   ; la bomba: FFh, cayendo; otra cosa, la explosion
	and a			;8c99   ; no hay
	ret z			;8c9a
	cp 0ffh		;8c9b   ; ya ha estallado
	jp nz,dura_la_explosion		;8c9d
	ld a,(0e04eh)		;8ca0   ; la altitud de la bomba
	cp 005h		;8ca3   ; ha llegado al suelo
	jr c,estalla_la_bomba		;8ca5
	sub 005h		;8ca7   ; cinco menos
	ld (0e04eh),a		;8ca9   ; la altitud de la bomba
	ld a,(0e04dh)		;8cac   ; hacia donde cae la bomba
	dec a			;8caf   ; al norte
	jr z,bomba_al_norte		;8cb0
	dec a			;8cb2   ; al noreste
	jr z,bomba_al_noreste		;8cb3
	dec a			;8cb5   ; al este
	jr z,bomba_al_este		;8cb6
	dec a			;8cb8   ; al sureste
	jr z,bomba_al_sureste		;8cb9
	dec a			;8cbb   ; al sur
	jr z,bomba_al_sur		;8cbc
	dec a			;8cbe   ; al suroeste
	jr z,bomba_al_suroeste		;8cbf
	dec a			;8cc1   ; al oeste
	jr z,bomba_al_oeste		;8cc2
	dec a			;8cc4   ; al noroeste
	jr z,bomba_al_noroeste		;8cc5
	ret			;8cc7
bomba_al_noreste:
	call bomba_al_norte		;8cc8
	jr bomba_al_este		;8ccb
bomba_al_sureste:
	call bomba_al_este		;8ccd
	jr bomba_al_sur		;8cd0
bomba_al_suroeste:
	call bomba_al_oeste		;8cd2
	jr bomba_al_sur		;8cd5
bomba_al_noroeste:
	call bomba_al_oeste		;8cd7
	jr bomba_al_norte		;8cda
bomba_al_norte:
	ld a,(0e04ch)		;8cdc   ; la linea de la bomba
	and a			;8cdf   ; fuera del mapa
	call z,bomba_perdida		;8ce0   ; la bomba se sale del mapa
	dec a			;8ce3
	ld (0e04ch),a		;8ce4   ; la linea de la bomba
	ret			;8ce7
bomba_al_sur:
	ld a,(0e04ch)		;8ce8   ; la linea de la bomba
	cp 06ch		;8ceb   ; fuera del mapa
	call z,bomba_perdida		;8ced   ; la bomba se sale del mapa
	inc a			;8cf0
	ld (0e04ch),a		;8cf1   ; la linea de la bomba
	ret			;8cf4
bomba_al_oeste:
	ld a,(0e04bh)		;8cf5   ; la columna de la bomba
	and a			;8cf8   ; fuera del mapa
	call z,bomba_perdida		;8cf9   ; la bomba se sale del mapa
	dec a			;8cfc
	ld (0e04bh),a		;8cfd   ; la columna de la bomba
	ret			;8d00
bomba_al_este:
	ld a,(0e04bh)		;8d01   ; la columna de la bomba
	cp 036h		;8d04   ; fuera del mapa
	call z,bomba_perdida		;8d06   ; la bomba se sale del mapa
	inc a			;8d09
	ld (0e04bh),a		;8d0a   ; la columna de la bomba
	ret			;8d0d
bomba_perdida:		; la bomba se sale del mapa
	xor a			;8d0e
	ld (0e04fh),a		;8d0f   ; la bomba: FFh, cayendo; otra cosa, la explosion
	ret			;8d12
estalla_la_bomba:
	ld a,010h		;8d13   ; dieciseis vueltas de explosion
	ld (0e04fh),a		;8d15   ; la bomba: FFh, cayendo; otra cosa, la explosion
	ld a,(0e04bh)		;8d18   ; la columna de la bomba
	ld c,a			;8d1b
	ld a,(0e04ch)		;8d1c   ; la linea de la bomba
	ld b,a			;8d1f
	ld hl,0c000h		;8d20   ; el mapa, 54 por 108
	ld de,00036h		;8d23   ; 54 caracteres por linea
estalla_la_bomba_2:
	add hl,de			;8d26
	djnz estalla_la_bomba_2		;8d27
	add hl,bc			;8d29
	ld a,(hl)			;8d2a
	cp 0b5h		;8d2b   ; un helipuerto son cuatro caracteres
	ret nc			;8d2d
	cp 0b1h		;8d2e   ; del B1h al B4h
	ret c			;8d30
	ld a,001h		;8d31
	ld (0e04ah),a		;8d33   ; la bomba ha dado en el blanco
	ld a,(0e04bh)		;8d36   ; la columna de la bomba
	ld c,a			;8d39
	ld a,(0e04ch)		;8d3a   ; la linea de la bomba
	ld b,a			;8d3d
	ld a,057h		;8d3e   ; ese trozo, borrado del mapa
	call cambia_el_mapa		;8d40   ; pone un caracter en el mapa
	ret			;8d43
dura_la_explosion:
	ld a,(0e04fh)		;8d44   ; la bomba: FFh, cayendo; otra cosa, la explosion
	and a			;8d47   ; ya ha terminado
	ret z			;8d48
	dec a			;8d49
	ld (0e04fh),a		;8d4a   ; la bomba: FFh, cayendo; otra cosa, la explosion
	ret			;8d4d

; ----------------------------------------------------------------------
; ===== LOS RUIDOS DEL AVION =====
; ----------------------------------------------------------------------
ruido_del_motor:		; el motor, subiendo
	ld a,(0e050h)		;8d4e   ; el motor ya suena
	or a			;8d51   ; ya suena
	jr nz,acelera_el_motor		;8d52
	ld hl,08d90h		;8d54   ; sonido motor
	xor a			;8d57
ruido_del_motor_2:
	ld e,(hl)			;8d58
	push hl			;8d59
	push af			;8d5a
	call 00093h		;8d5b   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;8d5e
	pop hl			;8d5f
	inc hl			;8d60
	inc a			;8d61
	cp 007h		;8d62   ; el mezclador va aparte
	call z,pone_el_mezclador_sin_tocar_los_puertos		;8d64   ; pone las voces y respeta los dos puertos
	cp 00eh		;8d67   ; del 0 al 13
	jr nz,ruido_del_motor_2		;8d69
	ld a,0ffh		;8d6b   ; empieza lento
	ld (0e050h),a		;8d6d   ; el motor ya suena
	ld (0e051h),a		;8d70   ; el tono del motor
	xor a			;8d73
	ld (0e052h),a		;8d74   ; cada cuanto cambia el tono del motor
	ret			;8d77
acelera_el_motor:
	ld a,(0e052h)		;8d78   ; cada cuanto cambia el tono del motor
	sub 001h		;8d7b   ; una vuelta de cada 256
	ld (0e052h),a		;8d7d   ; cada cuanto cambia el tono del motor
	ret nz			;8d80
	ld a,(0e051h)		;8d81   ; el tono del motor
	or a			;8d84   ; ya no puede ir mas deprisa
	ret z			;8d85
	dec a			;8d86
	ld (0e051h),a		;8d87   ; el tono del motor
	ld e,a			;8d8a
	ld a,00bh		;8d8b   ; el periodo de la envolvente
	jp 00093h		;8d8d   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS sonido_motor: Catorce registros del PSG, del 0 al 13
;   0x8d90..0x8d9e  (14 bytes)
DATA_sonido_motor:
	defb 000h,000h,000h,000h,000h,000h,00fh,000h,010h,010h,010h,0ffh,000h,008h	; 8d90  ..............

; ======================================================================
; CODIGO 0x8d9e..0x8df5  (87 bytes)
; ======================================================================


ruido_del_giro:		; el silbido del giro
	ld a,(0e050h)		;8d9e   ; el motor ya suena
	or a			;8da1   ; ya suena
	jr nz,baja_el_silbido		;8da2
	ld hl,08df5h		;8da4   ; sonido giro
	call pone_el_mezclador_sin_tocar_los_puertos		;8da7   ; pone las voces y respeta los dos puertos
ruido_del_giro_2:
	ld e,(hl)			;8daa
	push hl			;8dab
	push af			;8dac
	call 00093h		;8dad   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;8db0
	pop hl			;8db1
	inc hl			;8db2
	inc a			;8db3
	cp 00eh		;8db4   ; hasta el 13
	jr nz,ruido_del_giro_2		;8db6
	ld a,0ffh		;8db8   ; ya suena
	ld (0e050h),a		;8dba   ; el motor ya suena
	ld a,01eh		;8dbd   ; treinta pasos
	ld (0e051h),a		;8dbf   ; el tono del motor
	xor a			;8dc2
	ld (0e052h),a		;8dc3   ; cada cuanto cambia el tono del motor
	ret			;8dc6
baja_el_silbido:
	ld a,(0e052h)		;8dc7   ; cada cuanto cambia el tono del motor
	sub 003h		;8dca   ; cada tres vueltas de 256
	ld (0e052h),a		;8dcc   ; cada cuanto cambia el tono del motor
	ret nz			;8dcf
	ld a,(0e051h)		;8dd0   ; el tono del motor
	or a			;8dd3   ; ya ha bajado del todo
	ret z			;8dd4
	dec a			;8dd5
	ld (0e051h),a		;8dd6   ; el tono del motor
	push af			;8dd9
	add a,046h		;8dda   ; la voz A
	ld e,a			;8ddc
	ld a,000h		;8ddd   ; su tono
	call 00093h		;8ddf   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;8de2
	push af			;8de3
	add a,028h		;8de4   ; la voz B, mas aguda
	ld e,a			;8de6
	ld a,002h		;8de7   ; su tono
	call 00093h		;8de9   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;8dec
	add a,078h		;8ded   ; la voz C, mas grave
	ld e,a			;8def
	ld a,004h		;8df0   ; su tono
	jp 00093h		;8df2   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS sonido_giro: El mezclador y los registros del 8 al 13
;   0x8df5..0x8dfc  (7 bytes)
DATA_sonido_giro:
	defb 020h,009h,008h,009h,000h,000h,000h	; 8df5

; ======================================================================
; CODIGO 0x8dfc..0x8e68  (108 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== CHOCAR =====
; ----------------------------------------------------------------------
se_acabo_el_tiempo:
	call silencio_total		;8dfc   ; los tres volumenes, a cero
cae_dando_vueltas:
	ld a,(0e00ah)		;8dff   ; la altitud
	or a			;8e02   ; ya esta en el suelo
	jr z,se_estrella		;8e03   ; un avion menos
	dec a			;8e05
	ld (0e00ah),a		;8e06   ; la altitud
	or a			;8e09   ; acaba de llegar
	jr z,se_estrella		;8e0a   ; un avion menos
	ld a,(0e009h)		;8e0c   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	cp 001h		;8e0f   ; gira a la izquierda mientras cae
	jr nz,cae_dando_vueltas_2		;8e11
	ld a,009h		;8e13   ; del uno, al ocho
cae_dando_vueltas_2:
	dec a			;8e15
	ld (0e009h),a		;8e16   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	call dibuja_el_avion		;8e19   ; coloca la pantalla en el mapa y dibuja el avion
	call dibuja_la_sombra		;8e1c   ; dibuja la sombra, mas lejos cuanto mas alto
	call espera_corta		;8e1f   ; espera 4.095 pasos
	jr cae_dando_vueltas		;8e22
se_estrella:		; un avion menos
	call silencio_total		;8e24   ; los tres volumenes, a cero
	ld hl,098ddh		;8e27   ; ruido choque
	call toca_un_ruido		;8e2a   ; pone los catorce registros del PSG, del 13 al 0
	xor a			;8e2d
	ld (0e00ah),a		;8e2e   ; la altitud
	call dibuja_el_avion		;8e31   ; coloca la pantalla en el mapa y dibuja el avion
	call dibuja_la_sombra		;8e34   ; dibuja la sombra, mas lejos cuanto mas alto
	call espera_corta		;8e37   ; espera 4.095 pasos
	inc sp			;8e3a   ; fuera la vuelta que quedaba pendiente
	inc sp			;8e3b
	jp pierde_un_avion		;8e3c   ; un avion menos
se_sale_del_mapa:
	call silencio_total		;8e3f   ; los tres volumenes, a cero
	ld hl,098ddh		;8e42   ; ruido choque
	call toca_un_ruido		;8e45   ; pone los catorce registros del PSG, del 13 al 0
	call espera_corta		;8e48   ; espera 4.095 pasos
	ld hl,08e68h		;8e4b   ; letras out of range
	ld de,03927h		;8e4e
	ld bc,0000ch		;8e51   ; doce letras
	call 0005ch		;8e54   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call espera_corta		;8e57   ; espera 4.095 pasos
	inc sp			;8e5a   ; fuera la vuelta que quedaba pendiente
	inc sp			;8e5b
	jp pierde_un_avion		;8e5c   ; un avion menos
espera_corta:		; espera 4.095 pasos
	ld hl,00fffh		;8e5f
espera_corta_2:
	dec hl			;8e62
	ld a,h			;8e63
	or l			;8e64
	jr nz,espera_corta_2		;8e65
	ret			;8e67

; ----------------------------------------------------------------------
; DATOS letras_out_of_range: OUT OF RANGE
;   0x8e68..0x8e74  (12 bytes)
DATA_letras_out_of_range:
	defb 00ch,011h,010h,059h,00ch,004h,059h,00eh,000h,00bh,005h,003h	; 8e68  ...Y..Y.....

; ======================================================================
; CODIGO 0x8e74..0x8f4a  (214 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MAPA PEQUENO =====
; ----------------------------------------------------------------------
punto_en_el_mapa_pequeno:		; el punto blanco del mapa y el de la altitud
	ld a,(0e008h)		;8e74   ; la linea del avion en el mapa
	call por_ocho_entre_nueve		;8e77   ; de caracteres del mapa a puntos del mapa pequeno
	ld (0e03ch),a		;8e7a   ; la linea en el mapa pequeno
	ld a,(0e007h)		;8e7d   ; la columna del avion en el mapa
	call por_ocho_entre_nueve		;8e80   ; de caracteres del mapa a puntos del mapa pequeno
	ld (0e03dh),a		;8e83   ; la columna en el mapa pequeno
	ld a,006h		;8e86   ; la altitud, entre seis
	ld e,a			;8e88
	ld a,(0e00ah)		;8e89   ; la altitud
	ld l,a			;8e8c
	xor a			;8e8d
	ld h,a			;8e8e
	call divide_y_redondea		;8e8f
	ld (0e03eh),a		;8e92   ; la altitud en el medidor
	jp pone_los_dos_puntos		;8e95
por_ocho_entre_nueve:		; de caracteres del mapa a puntos del mapa pequeno
	ld h,a			;8e98
	ld a,008h		;8e99   ; por ocho
	ld e,a			;8e9b
	call multiplica		;8e9c   ; multiplica H por E
	ld a,009h		;8e9f   ; entre nueve
	ld e,a			;8ea1
divide_y_redondea:
	call divide		;8ea2   ; divide HL entre E
	ld a,h			;8ea5
	ret			;8ea6
pone_los_dos_puntos:
	ld a,(0e03ch)		;8ea7   ; la linea en el mapa pequeno
	ld b,a			;8eaa
	ld a,018h		;8eab   ; desde la linea 24
	add a,b			;8ead
	ld hl,03b60h		;8eae
	call 0004dh		;8eb1   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e03dh)		;8eb4   ; la columna en el mapa pequeno
	ld b,a			;8eb7
	ld a,0c8h		;8eb8   ; desde la columna 200
	add a,b			;8eba
	push af			;8ebb
	ld hl,03b61h		;8ebc
	call 0004dh		;8ebf   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8ec2
	ld hl,03b65h		;8ec3
	call 0004dh		;8ec6   ; BIOS WRTVRM - Writes data in VRAM
	ld a,008h		;8ec9   ; el dibujo del punto
	push af			;8ecb
	ld hl,03b62h		;8ecc
	call 0004dh		;8ecf   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8ed2
	ld hl,03b66h		;8ed3
	call 0004dh		;8ed6   ; BIOS WRTVRM - Writes data in VRAM
	ld a,00fh		;8ed9   ; blanco
	push af			;8edb
	ld hl,03b63h		;8edc
	call 0004dh		;8edf   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8ee2
	ld hl,03b67h		;8ee3
	call 0004dh		;8ee6   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e03eh)		;8ee9   ; la altitud en el medidor
	ld b,a			;8eec
	ld a,0a6h		;8eed   ; desde la linea 166, hacia arriba
	sub b			;8eef
	ld hl,03b64h		;8ef0
	call 0004dh		;8ef3   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8ef6
borra_los_dibujos:		; borra dibujos y colores de los tres tercios
	call borra_el_primer_tercio		;8ef7
	call borra_el_segundo_tercio		;8efa
	jp borra_el_ultimo_tercio		;8efd
borra_el_primer_tercio:
	xor a			;8f00
	ld hl,00000h		;8f01
	ld bc,00800h		;8f04
	call 00056h		;8f07   ; BIOS FILVRM - Fills VRAM with value
	xor a			;8f0a
	ld hl,02000h		;8f0b
	ld bc,00800h		;8f0e
	jp 00056h		;8f11   ; BIOS FILVRM - Fills VRAM with value
borra_el_segundo_tercio:
	xor a			;8f14
	ld hl,00800h		;8f15
	ld bc,00800h		;8f18
	call 00056h		;8f1b   ; BIOS FILVRM - Fills VRAM with value
	xor a			;8f1e
	ld hl,02800h		;8f1f
	ld bc,00800h		;8f22
	jp 00056h		;8f25   ; BIOS FILVRM - Fills VRAM with value
borra_el_ultimo_tercio:
	xor a			;8f28
	ld hl,01000h		;8f29
	ld bc,00800h		;8f2c
	call 00056h		;8f2f   ; BIOS FILVRM - Fills VRAM with value
	xor a			;8f32
	ld hl,03000h		;8f33
	ld bc,00800h		;8f36
	jp 00056h		;8f39   ; BIOS FILVRM - Fills VRAM with value
quita_los_sprites:		; quita todos los sprites
	ld hl,03b00h		;8f3c
	ld b,000h		;8f3f   ; 256 bytes
quita_los_sprites_2:
	ld a,0d1h		;8f41   ; fuera de la pantalla
	call 0004dh		;8f43   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8f46
	djnz quita_los_sprites_2		;8f47
	ret			;8f49

; ----------------------------------------------------------------------
; DATOS vuelta_de_mas_2: Un RET al que no llega nadie
;   0x8f4a..0x8f4b  (1 bytes)
DATA_vuelta_de_mas_2:
	defb 0c9h	; 8f4a

; ======================================================================
; CODIGO 0x8f4b..0x9151  (518 bytes)
; ======================================================================


multiplica:		; multiplica H por E
	ld d,000h		;8f4b
	ld l,d			;8f4d
	ld b,008h		;8f4e   ; ocho bits
multiplica_2:
	add hl,hl			;8f50   ; por 2
	jr nc,multiplica_3		;8f51
	add hl,de			;8f53
multiplica_3:
	djnz multiplica_2		;8f54
	ret			;8f56
divide:		; divide HL entre E
	ld b,008h		;8f57   ; ocho bits
	xor a			;8f59
divide_2:
	adc hl,hl		;8f5a
	ld a,h			;8f5c
	jr c,divide_3		;8f5d
	cp e			;8f5f
	jr c,divide_4		;8f60
divide_3:
	sub e			;8f62
	ld h,a			;8f63
	xor a			;8f64
divide_4:
	ccf			;8f65   ; un bit mas del cociente
	djnz divide_2		;8f66
	rl l		;8f68   ; el ultimo
	ld a,h			;8f6a
	ld h,l			;8f6b
	ld l,a			;8f6c
	ret			;8f6d
monta_el_mapa:		; monta el mapa entero con bloques de seis por seis
	ld a,(0db11h)		;8f6e   ; que mapa es; siempre el 0
	ld h,a			;8f71
	ld e,0a2h		;8f72   ; 162 bytes por mapa: esta preparado para mas de uno
	call multiplica		;8f74   ; multiplica H por E
	ld de,0a49ch		;8f77
	add hl,de			;8f7a
	push hl			;8f7b
	pop ix		;8f7c
	ld de,0c000h		;8f7e   ; el mapa, 54 por 108
	ld b,012h		;8f81   ; 18 filas
monta_una_fila:
	push bc			;8f83
	ld b,009h		;8f84   ; de 9 bloques
monta_un_bloque:
	push bc			;8f86
	push de			;8f87
	ld a,(ix+000h)		;8f88   ; que bloque va aqui
	ld e,a			;8f8b
	ld h,024h		;8f8c   ; 36 bytes por bloque
	call multiplica		;8f8e   ; multiplica H por E
	pop de			;8f91
	ld bc,09c2ch		;8f92   ; bloques
	add hl,bc			;8f95
	ld b,006h		;8f96   ; seis lineas
monta_una_linea:
	push bc			;8f98
	ld bc,00006h		;8f99
	ldir		;8f9c   ; 6 bytes
	ld bc,00030h		;8f9e   ; hasta la linea siguiente del mapa
	ex de,hl			;8fa1
	add hl,bc			;8fa2
	ex de,hl			;8fa3
	pop bc			;8fa4
	djnz monta_una_linea		;8fa5
	ex de,hl			;8fa7
	ld de,00144h		;8fa8   ; seis lineas atras
	and a			;8fab
	sbc hl,de		;8fac
	ld de,00006h		;8fae   ; el bloque de al lado
	add hl,de			;8fb1
	ex de,hl			;8fb2
	inc ix		;8fb3
	pop bc			;8fb5
	djnz monta_un_bloque		;8fb6
	ld hl,0010eh		;8fb8   ; la fila siguiente
	add hl,de			;8fbb
	ex de,hl			;8fbc
	pop bc			;8fbd
	djnz monta_una_fila		;8fbe
	push ix		;8fc0
	pop hl			;8fc2
	ret			;8fc3
azar:		; un numero al azar, de 0 a 15
	ld a,r		;8fc4
	ld l,a			;8fc6
	ld h,010h		;8fc7   ; lee un byte cualquiera de la BIOS
	ld a,(hl)			;8fc9
	and 00fh		;8fca   ; de 0 a 15
	ld (0e004h),a		;8fcc   ; el ultimo numero al azar
	ret			;8fcf

; ----------------------------------------------------------------------
; ===== EL RELOJ Y LOS PUNTOS =====
; ----------------------------------------------------------------------
cuenta_el_tiempo:		; suma un segundo cada dos vueltas
	ld a,(0e048h)		;8fd0   ; el reloj cuenta una de cada dos vueltas
	inc a			;8fd3
	ld (0e048h),a		;8fd4   ; el reloj cuenta una de cada dos vueltas
	cp 002h		;8fd7   ; una de cada dos
	ret c			;8fd9
	xor a			;8fda
	ld (0e048h),a		;8fdb   ; el reloj cuenta una de cada dos vueltas
	ld a,(0db10h)		;8fde   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	cp 003h		;8fe1   ; en FLYING TIME hay mas reglas
	call z,reglas_del_tiempo		;8fe3   ; en FLYING TIME: cuenta hasta que se toca tierra
	ld a,(0e03ah)		;8fe6   ; los segundos
	inc a			;8fe9
	cp 03ch		;8fea   ; sesenta
	jr z,otro_minuto		;8fec
	ld (0e03ah),a		;8fee   ; los segundos
	jr escribe_el_tiempo		;8ff1
otro_minuto:
	xor a			;8ff3
	ld (0e03ah),a		;8ff4   ; los segundos
	ld a,(0e03bh)		;8ff7   ; los minutos
	inc a			;8ffa
	ld (0e03bh),a		;8ffb   ; los minutos
	ld a,(0db10h)		;8ffe   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	cp 003h		;9001   ; en FLYING TIME no se cae
	jp z,reglas_del_tiempo		;9003   ; en FLYING TIME: cuenta hasta que se toca tierra
	ld a,(0e03bh)		;9006   ; los minutos
	cp 00ah		;9009   ; diez minutos: se acabo
	jp z,se_acabo_el_tiempo		;900b
escribe_el_tiempo:
	ld a,(0e03ah)		;900e   ; los segundos
	ld l,a			;9011
	xor a			;9012
	ld h,a			;9013
	ld de,03a34h		;9014
	call escribe_dos_cifras		;9017   ; escribe HL en dos cifras
	ld a,(0e03bh)		;901a   ; los minutos
	ld l,a			;901d
	xor a			;901e
	ld h,a			;901f
	ld de,03a31h		;9020
	call escribe_dos_cifras		;9023   ; escribe HL en dos cifras
	ret			;9026
reglas_del_tiempo:		; en FLYING TIME: cuenta hasta que se toca tierra
	ld a,(0e05ah)		;9027   ; ha volado ya en la prueba del tiempo
	or a			;902a   ; aun no ha despegado
	jr z,reglas_del_tiempo_2		;902b
	ld a,(0e025h)		;902d   ; esta volando
	or a			;9030   ; sigue volando
	jr nz,reglas_del_tiempo_2		;9031
	call apunta_los_puntos		;9033   ; guarda el tiempo y los puntos de la prueba
	jp prueba_superada		;9036   ; ensena los puntos y pasa a la prueba siguiente
reglas_del_tiempo_2:
	ld a,(0e03bh)		;9039   ; los minutos
	cp 001h		;903c   ; ha pasado un minuto
	jr nc,reglas_del_tiempo_3		;903e
	ld a,(0e03ah)		;9040   ; los segundos
	cp 01eh		;9043   ; treinta segundos para despegar
	ret c			;9045
reglas_del_tiempo_3:
	ld a,(0e03bh)		;9046   ; los minutos
	cp 00ah		;9049   ; diez minutos: el maximo
	push af			;904b
	call z,apunta_los_puntos		;904c   ; guarda el tiempo y los puntos de la prueba
	pop af			;904f
	jp z,prueba_superada		;9050   ; ensena los puntos y pasa a la prueba siguiente
	ld a,(0e025h)		;9053   ; esta volando
	or a			;9056   ; sigue volando
	jr nz,ya_ha_volado		;9057
	jp se_estrella		;9059   ; un avion menos
ya_ha_volado:
	ld a,(0e05ah)		;905c   ; ha volado ya en la prueba del tiempo
	inc a			;905f
	ld (0e05ah),a		;9060   ; ha volado ya en la prueba del tiempo
	ret			;9063
escribe_dos_cifras:		; escribe HL en dos cifras
	push de			;9064
	jr desde_las_decenas		;9065
escribe_tres_cifras:		; escribe HL en tres cifras
	push de			;9067
	jr desde_las_centenas		;9068
escribe_cuatro_cifras:		; escribe HL en cuatro cifras
	push de			;906a
	ld bc,003e8h		;906b   ; los millares
	call escribe_una_cifra		;906e
desde_las_centenas:
	ld bc,00064h		;9071   ; las centenas
	call escribe_una_cifra		;9074
desde_las_decenas:
	ld bc,0000ah		;9077   ; las decenas
	call escribe_una_cifra		;907a
	ld bc,00001h		;907d   ; las unidades
	call escribe_una_cifra		;9080
	xor a			;9083
	ld (0e059h),a		;9084   ; con que cifras se escribe: 0, las del panel; 1, las negras
	pop hl			;9087
	ret			;9088
escribe_una_cifra:
	xor a			;9089
	and a			;908a
escribe_una_cifra_2:
	inc a			;908b
	sbc hl,bc		;908c
	jp nc,escribe_una_cifra_2		;908e
	add hl,bc			;9091
	dec a			;9092
	ex de,hl			;9093
	push af			;9094
	ld b,08ah		;9095   ; las del panel
	ld a,(0e059h)		;9097   ; con que cifras se escribe: 0, las del panel; 1, las negras
	or a			;909a   ; las de la pantalla de puntos
	jr z,escribe_una_cifra_3		;909b
	ld b,0aeh		;909d   ; las negras
escribe_una_cifra_3:
	pop af			;909f
	add a,b			;90a0
	call 0004dh		;90a1   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;90a4
	ex de,hl			;90a5
	ret			;90a6
apunta_los_puntos:		; guarda el tiempo y los puntos de la prueba
	ld a,(0e03bh)		;90a7   ; los minutos
	ld b,a			;90aa
	ld a,(0e03ah)		;90ab   ; los segundos
	ld c,a			;90ae
	ld a,(0db10h)		;90af   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	sla a		;90b2   ; dos bytes por prueba
	ld d,000h		;90b4   ; A, en DE
	ld e,a			;90b6
	ld hl,0db30h		;90b7   ; el tiempo de cada prueba, minutos y segundos
	add hl,de			;90ba
	ld (hl),b			;90bb   ; el tiempo de cada prueba, minutos y segundos
	inc hl			;90bc
	ld (hl),c			;90bd
	ld h,b			;90be
	ld e,03ch		;90bf   ; sesenta segundos por minuto
	push bc			;90c1
	call multiplica		;90c2   ; multiplica H por E
	pop bc			;90c5
	ld d,000h		;90c6
	ld e,c			;90c8
	add hl,de			;90c9
	ex de,hl			;90ca
	ld b,003h		;90cb   ; por ocho
por_ocho:
	sla e		;90cd   ; DE por 2
	rl d		;90cf
	djnz por_ocho		;90d1
	ld a,(0db10h)		;90d3   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	cp 003h		;90d6   ; en FLYING TIME, cuanto mas mejor
	jr nc,apunta_los_puntos_2		;90d8
	ld hl,01770h		;90da   ; en las demas, 6.000 menos ocho por segundo
	sbc hl,de		;90dd
	ex de,hl			;90df
apunta_los_puntos_2:
	sla a		;90e0
	ld b,000h		;90e2
	ld c,a			;90e4
	ld hl,0db20h		;90e5   ; los puntos de cada prueba, dos bytes cada una
	add hl,bc			;90e8
	ld (hl),d			;90e9   ; los puntos de cada prueba, dos bytes cada una
	inc hl			;90ea
	ld (hl),e			;90eb
	ret			;90ec
escribe_los_resultados:		; escribe tiempos y puntos en la pantalla de resultados
	ld hl,03a23h		;90ed
	ex de,hl			;90f0
	ld hl,0db30h		;90f1   ; el tiempo de cada prueba, minutos y segundos
	ld b,004h		;90f4   ; cuatro pruebas
escribe_los_resultados_2:
	push bc			;90f6
	ld a,(hl)			;90f7   ; el tiempo de cada prueba, minutos y segundos
	ld c,a			;90f8
	ld b,000h		;90f9
	push de			;90fb
	push hl			;90fc
	ld h,b			;90fd
	ld l,c			;90fe
	ld a,001h		;90ff   ; en negro
	ld (0e059h),a		;9101   ; con que cifras se escribe: 0, las del panel; 1, las negras
	call escribe_dos_cifras		;9104   ; escribe HL en dos cifras
	pop hl			;9107
	pop de			;9108
	inc de			;9109
	inc de			;910a
	inc de			;910b
	inc hl			;910c
	push de			;910d
	push hl			;910e
	ld a,(hl)			;910f
	ld c,a			;9110
	ld b,000h		;9111
	ld h,b			;9113
	ld l,c			;9114
	ld a,001h		;9115   ; en negro
	ld (0e059h),a		;9117   ; con que cifras se escribe: 0, las del panel; 1, las negras
	call escribe_dos_cifras		;911a   ; escribe HL en dos cifras
	pop hl			;911d
	pop de			;911e
	inc hl			;911f
	ld bc,00004h		;9120   ; la prueba siguiente
	ex de,hl			;9123
	add hl,bc			;9124
	ex de,hl			;9125
	pop bc			;9126
	djnz escribe_los_resultados_2		;9127
	ld hl,03a64h		;9129
	ex de,hl			;912c
	ld hl,0db20h		;912d   ; los puntos de cada prueba, dos bytes cada una
	ld b,004h		;9130   ; cuatro pruebas
escribe_los_resultados_3:
	push bc			;9132
	ld a,(hl)			;9133   ; los puntos de cada prueba, dos bytes cada una
	ld b,a			;9134
	inc hl			;9135
	ld a,(hl)			;9136
	ld c,a			;9137
	inc hl			;9138
	push hl			;9139
	push de			;913a
	ld h,b			;913b
	ld l,c			;913c
	ld a,001h		;913d   ; en negro
	ld (0e059h),a		;913f   ; con que cifras se escribe: 0, las del panel; 1, las negras
	call escribe_cuatro_cifras		;9142   ; escribe HL en cuatro cifras
	pop de			;9145
	pop hl			;9146
	ld bc,00007h		;9147   ; la prueba siguiente
	ex de,hl			;914a
	add hl,bc			;914b
	ex de,hl			;914c
	pop bc			;914d
	djnz escribe_los_resultados_3		;914e
	ret			;9150

; ----------------------------------------------------------------------
; DATOS sprites_pequenos: Doce de 8 por 8: la flecha, los puntos del mapa y la
;   bomba
;   0x9151..0x91b1  (96 bytes)
DATA_sprites_pequenos:
	defb 03ch,076h,0f3h,081h,081h,0f3h,076h,03ch,03ch,06eh,0cfh,081h,081h,0cfh,06eh,03ch	; 9151  <v....v<<n....n<
	defb 0c0h,0c0h,000h,000h,000h,000h,000h,000h,042h,0ffh,042h,05ah,05ah,042h,0ffh,042h	; 9161  ........B.BZZB.B
	defb 018h,018h,0ffh,0ffh,018h,018h,03ch,03ch,0c0h,0e6h,07eh,03ch,01ch,0aeh,0c7h,063h	; 9171  ......<<..~<...c
	defb 00ch,00ch,0cch,0ffh,0ffh,0cch,00ch,00ch,063h,0c7h,0aeh,01ch,03ch,07eh,0e6h,0c0h	; 9181  ........c...<~..
	defb 03ch,03ch,018h,018h,0ffh,0ffh,018h,018h,0c6h,0e3h,075h,038h,03ch,07eh,067h,003h	; 9191  <<........u8<~g.
	defb 030h,030h,033h,0ffh,0ffh,033h,030h,030h,003h,067h,07eh,03ch,038h,075h,0e3h,0c6h	; 91a1  003..300.g~<8u..

; ----------------------------------------------------------------------
; DATOS sprites_del_avion: Dieciseis de 32 bytes: ocho direcciones en dos
;   tamanos
;   0x91b1..0x93b1  (512 bytes)
DATA_sprites_del_avion:
	defb 000h,000h,001h,003h,003h,03fh,03fh,003h,001h,001h,001h,001h,003h,003h,000h,000h	; 91b1  .....??.........
	defb 000h,000h,000h,080h,080h,0f8h,0f8h,080h,000h,000h,000h,000h,080h,080h,000h,000h	; 91c1  ................
	defb 000h,000h,008h,01ch,00eh,007h,003h,001h,003h,003h,014h,038h,01ch,008h,000h,000h	; 91d1  ...........8....
	defb 000h,000h,000h,000h,030h,0f0h,0e0h,0e0h,0e0h,070h,038h,01ch,008h,000h,000h,000h	; 91e1  ....0....p8.....
	defb 000h,000h,000h,000h,000h,000h,030h,03fh,030h,000h,000h,000h,000h,000h,000h,000h	; 91f1  ......0?0.......
	defb 000h,000h,060h,060h,060h,060h,0f8h,0fch,0f8h,060h,060h,060h,060h,000h,000h,000h	; 9201  ..````...````...
	defb 000h,000h,008h,01ch,038h,014h,003h,003h,001h,003h,007h,00eh,01ch,008h,000h,000h	; 9211  ....8...........
	defb 000h,000h,000h,008h,01ch,038h,070h,0e0h,0e0h,0e0h,0f0h,030h,000h,000h,000h,000h	; 9221  .....8p....0....
	defb 000h,000h,001h,001h,000h,000h,000h,000h,001h,01fh,01fh,001h,001h,000h,000h,000h	; 9231  ................
	defb 000h,000h,0c0h,0c0h,080h,080h,080h,080h,0c0h,0fch,0fch,0c0h,0c0h,080h,000h,000h	; 9241  ................
	defb 000h,000h,000h,010h,038h,01ch,00eh,007h,007h,007h,00fh,00ch,000h,000h,000h,000h	; 9251  ....8...........
	defb 000h,000h,010h,038h,01ch,028h,0c0h,0c0h,080h,0c0h,0e0h,070h,038h,010h,000h,000h	; 9261  ...8.(.....p8...
	defb 000h,000h,000h,006h,006h,006h,006h,01fh,03fh,01fh,006h,006h,006h,006h,000h,000h	; 9271  ........?.......
	defb 000h,000h,000h,000h,000h,000h,000h,00ch,0fch,00ch,000h,000h,000h,000h,000h,000h	; 9281  ................
	defb 000h,000h,000h,000h,00ch,00fh,007h,007h,007h,00eh,01ch,038h,010h,000h,000h,000h	; 9291  ...........8....
	defb 000h,000h,010h,038h,070h,0e0h,0c0h,080h,0c0h,0c0h,028h,01ch,038h,010h,000h,000h	; 92a1  ...8p.....(.8...
	defb 001h,001h,003h,003h,007h,07fh,07fh,003h,001h,001h,001h,001h,007h,007h,000h,000h	; 92b1  ................
	defb 080h,080h,0c0h,0c0h,0e0h,0feh,0feh,0c0h,080h,080h,080h,080h,0e0h,0e0h,000h,000h	; 92c1  ................
	defb 000h,018h,01ch,00eh,007h,003h,001h,001h,003h,007h,06eh,07ch,038h,01ch,00ch,000h	; 92d1  ..........n|8...
	defb 000h,000h,000h,018h,078h,0f0h,0f0h,0e0h,0f0h,038h,01ch,00eh,006h,000h,000h,000h	; 92e1  ....x....8......
	defb 000h,000h,000h,000h,000h,030h,030h,03fh,03fh,030h,030h,000h,000h,000h,000h,000h	; 92f1  .....00??00.....
	defb 060h,060h,060h,060h,060h,070h,0feh,0ffh,0feh,0f0h,060h,060h,060h,060h,060h,000h	; 9301  `````p....`````.
	defb 00ch,01ch,038h,078h,0fch,0ceh,007h,003h,001h,000h,000h,001h,003h,007h,00eh,00ch	; 9311  ..8x............
	defb 000h,000h,000h,000h,003h,007h,00eh,09ch,0f8h,0f0h,0f8h,0f8h,0bch,00ch,000h,000h	; 9321  ................
	defb 000h,000h,007h,007h,001h,001h,001h,001h,003h,0ffh,0ffh,007h,003h,003h,003h,001h	; 9331  ................
	defb 000h,000h,0e0h,0e0h,080h,080h,080h,080h,0c0h,0feh,0feh,0e0h,0c0h,0c0h,0c0h,080h	; 9341  ................
	defb 000h,000h,000h,060h,070h,038h,01ch,00fh,007h,00fh,00fh,01eh,018h,000h,000h,000h	; 9351  ...`p8..........
	defb 000h,030h,038h,01ch,03eh,076h,0e0h,0c0h,080h,080h,0c0h,0e0h,070h,038h,018h,000h	; 9361  .08.>v......p8..
	defb 000h,006h,006h,006h,006h,006h,00fh,07fh,0ffh,07fh,00eh,006h,006h,006h,006h,006h	; 9371  ................
	defb 000h,000h,000h,000h,000h,00ch,00ch,0fch,0fch,00ch,00ch,000h,000h,000h,000h,000h	; 9381  ................
	defb 000h,000h,030h,03dh,01fh,01fh,00fh,01fh,039h,070h,0e0h,0c0h,000h,000h,000h,000h	; 9391  ..0=....9p......
	defb 030h,070h,0e0h,0c0h,080h,000h,000h,080h,0c0h,0e0h,073h,03fh,01eh,01ch,038h,030h	; 93a1  0p........s?..80

; ======================================================================
; CODIGO 0x93b1..0x9477  (198 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS RELOJES DEL PANEL =====
; ----------------------------------------------------------------------
dibuja_los_relojes:		; dibuja la flecha del viento y la aguja
	ld a,(0e020h)		;93b1   ; de donde sopla el viento, de 1 a 8
	dec a			;93b4
	ld e,a			;93b5
	ld h,009h		;93b6   ; nueve caracteres por flecha
	call multiplica		;93b8   ; multiplica H por E
	ex de,hl			;93bb
	ld hl,09486h		;93bc   ; flechas del viento
	add hl,de			;93bf   ; el que toca
	ld de,03a63h		;93c0
	ld b,003h		;93c3   ; tres filas
	call dibuja_de_tres_en_tres		;93c5   ; dibuja B filas de tres caracteres
	ld a,(0e041h)		;93c8   ; la aguja parpadea entre dos dibujos
	or a			;93cb   ; la aguja tiembla
	jr z,dibuja_los_relojes_2		;93cc
	xor a			;93ce
	ld (0e041h),a		;93cf   ; la aguja parpadea entre dos dibujos
	ld hl,0950ah		;93d2   ; aguja 2
	jr dibuja_la_aguja		;93d5
dibuja_los_relojes_2:
	inc a			;93d7
	ld (0e041h),a		;93d8   ; la aguja parpadea entre dos dibujos
	ld hl,094ceh		;93db   ; aguja 1
dibuja_la_aguja:
	push hl			;93de
	ld a,(0e040h)		;93df   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	dec a			;93e2
	ld e,a			;93e3
	ld h,00ch		;93e4   ; doce caracteres por aguja
	call multiplica		;93e6   ; multiplica H por E
	ex de,hl			;93e9
	pop hl			;93ea
	add hl,de			;93eb
	ld de,03a49h		;93ec
	ld b,004h		;93ef   ; cuatro filas
	call dibuja_de_tres_en_tres		;93f1   ; dibuja B filas de tres caracteres
	ret			;93f4
dibuja_de_tres_en_tres:		; dibuja B filas de tres caracteres
	push bc			;93f5
	ld bc,00003h		;93f6
	push de			;93f9
	push hl			;93fa
	call 0005ch		;93fb   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;93fe
	pop de			;93ff
	ld bc,00003h		;9400
	add hl,bc			;9403
	ld bc,00020h		;9404   ; un renglon de la pantalla
	ex de,hl			;9407
	add hl,bc			;9408
	ex de,hl			;9409
	pop bc			;940a
	djnz dibuja_de_tres_en_tres		;940b
	ret			;940d
avisos_del_panel:		; DANGER y FUEL
	ld a,046h		;940e   ; la luz, apagada
	ld hl,03aceh		;9410
	call 0004dh		;9413   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e025h)		;9416   ; esta volando
	or a			;9419   ; en tierra no avisa
	jr z,sin_avisos		;941a
	ld a,(0e00ah)		;941c   ; la altitud
	cp 015h		;941f   ; por debajo de 21 de altitud
	jr c,hay_aviso		;9421
	ld hl,(0e022h)		;9423   ; el combustible
	ld de,002bch		;9426   ; o con menos de 700 de combustible
	call 00020h		;9429   ; BIOS DCOMPR - Compares HL with DE
	jr c,hay_aviso		;942c
sin_avisos:
	ld bc,00005h		;942e
	ld hl,09481h		;9431   ; letras en blanco
	ld de,03ab0h		;9434
	call 0005ch		;9437   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;943a
hay_aviso:
	ld hl,(0e022h)		;943b   ; el combustible
	ld a,h			;943e
	or l			;943f   ; aun queda algo
	jr nz,parpadea_el_aviso		;9440
	ld hl,09477h		;9442   ; letras fuel
	ld bc,00005h		;9445
	ld de,03ab0h		;9448
	call 0005ch		;944b   ; BIOS LDIRVM - Block transfers to VRAM from memory
parpadea_el_aviso:
	ld a,(0e043h)		;944e   ; cada cuanto cambia el aviso
	dec a			;9451
	ld (0e043h),a		;9452   ; cada cuanto cambia el aviso
	or a			;9455   ; una de cada tres vueltas
	ret nz			;9456
	ld a,003h		;9457   ; una de cada tres vueltas
	ld (0e043h),a		;9459   ; cada cuanto cambia el aviso
	ld a,064h		;945c   ; la luz, encendida
	ld hl,03aceh		;945e
	call 0004dh		;9461   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,(0e022h)		;9464   ; el combustible
	ld a,h			;9467
	or l			;9468   ; ya no queda nada
	ret z			;9469
	ld hl,0947ch		;946a   ; letras danger
	ld bc,00005h		;946d
	ld de,03ab0h		;9470
	call 0005ch		;9473   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;9476

; ----------------------------------------------------------------------
; DATOS letras_fuel: FUEL
;   0x9477..0x947c  (5 bytes)
DATA_letras_fuel:
	defb 0a9h,0aah,0abh,0ach,0adh	; 9477

; ----------------------------------------------------------------------
; DATOS letras_danger: DANGER
;   0x947c..0x9481  (5 bytes)
DATA_letras_danger:
	defb 0a4h,0a5h,0a6h,0a7h,0a8h	; 947c

; ----------------------------------------------------------------------
; DATOS letras_en_blanco: Cinco espacios
;   0x9481..0x9486  (5 bytes)
DATA_letras_en_blanco:
	defb 057h,057h,057h,057h,057h	; 9481

; ----------------------------------------------------------------------
; DATOS flechas_del_viento: Ocho, de 3 por 3 caracteres
;   0x9486..0x94ce  (72 bytes)
DATA_flechas_del_viento:
	defb 013h,065h,014h,00ah,066h,00ah,019h,00ah,01ah,013h,00ah,067h,00ah,068h,00ah,019h	; 9486  .e..f......g.h..
	defb 00ah,01ah,013h,00ah,014h,00ah,06ah,069h,019h,00ah,01ah,013h,00ah,014h,00ah,06ch	; 9496  ......ji.......l
	defb 00ah,019h,00ah,06bh,013h,00ah,014h,00ah,06eh,00ah,019h,06dh,01ah,013h,00ah,014h	; 94a6  ...k....n..m....
	defb 00ah,070h,00ah,06fh,00ah,01ah,013h,00ah,014h,071h,072h,00ah,019h,00ah,01ah,073h	; 94b6  .p.o.....qr....s
	defb 00ah,014h,00ah,074h,00ah,019h,00ah,01ah	; 94c6  ...t....

; ----------------------------------------------------------------------
; DATOS aguja_1: Cinco posturas de la aguja, de 3 por 4
;   0x94ce..0x950a  (60 bytes)
DATA_aguja_1:
	defb 02fh,00ah,075h,00ah,00ah,032h,048h,00ah,037h,03ch,00ah,00ah,02fh,077h,00ah,00ah	; 94ce  /.u..2H.7<../w..
	defb 078h,032h,048h,00ah,037h,03ch,00ah,00ah,02fh,00ah,00ah,07bh,07ch,032h,048h,00ah	; 94de  x2H.7<../..{|2H.
	defb 037h,03ch,00ah,00ah,02fh,00ah,00ah,00ah,00ah,032h,07fh,080h,037h,03ch,00ah,00ah	; 94ee  7<../....2..7<..
	defb 02fh,00ah,00ah,00ah,00ah,032h,048h,084h,037h,03ch,083h,00ah	; 94fe  /....2H.7<..

; ----------------------------------------------------------------------
; DATOS aguja_2: Las mismas, con el otro dibujo
;   0x950a..0x9546  (60 bytes)
DATA_aguja_2:
	defb 02fh,00ah,076h,00ah,00ah,032h,048h,00ah,037h,03ch,00ah,00ah,02fh,079h,00ah,00ah	; 950a  /.v..2H.7<../y..
	defb 07ah,032h,048h,00ah,037h,03ch,00ah,00ah,02fh,00ah,00ah,07dh,07eh,032h,048h,00ah	; 951a  z2H.7<../..}~2H.
	defb 037h,03ch,00ah,00ah,02fh,00ah,00ah,00ah,00ah,032h,081h,082h,037h,03ch,00ah,00ah	; 952a  7<../....2..7<..
	defb 02fh,00ah,00ah,00ah,00ah,032h,048h,086h,037h,03ch,085h,00ah	; 953a  /....2H.7<..

; ======================================================================
; CODIGO 0x9546..0x982c  (742 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
prepara_el_sonido:		; prepara el PSG y el gancho de la interrupcion
	di			;9546
	call 00090h		;9547   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	di			;954a
	xor a			;954b
	ld hl,0e400h		;954c   ; por donde va cada voz
	ld de,0e401h		;954f   ; por donde va cada voz
	ld bc,00100h		;9552
	ld (hl),a			;9555   ; por donde va cada voz
	ldir		;9556   ; 256 bytes
	ld ix,0fd9fh		;9558
	ld de,interrupcion_del_sonido		;955c
	ld (ix+000h),0c3h		;955f   ; un JP en FD9Fh
	ld (ix+001h),e		;9563   ; la direccion, byte bajo
	ld (ix+002h),d		;9566   ; la direccion, byte alto
	ld a,007h		;9569   ; que voces suenan
	call 00096h		;956b   ; BIOS RDPSG - Reads value from PSG-register
	and 0c0h		;956e   ; los puertos no se tocan
	or 038h		;9570   ; tono en las tres, sin ruido
	ld e,a			;9572
	ld a,007h		;9573
	call escribe_en_el_psg		;9575   ; escribe un registro del sonido y guarda copia
	ld e,000h		;9578
	ld a,008h		;957a   ; los tres volumenes, a cero
	call escribe_en_el_psg		;957c   ; escribe un registro del sonido y guarda copia
	inc a			;957f
	call escribe_en_el_psg		;9580   ; escribe un registro del sonido y guarda copia
	inc a			;9583
	call escribe_en_el_psg		;9584   ; escribe un registro del sonido y guarda copia
	ei			;9587
	ret			;9588
pone_voces:		; pone musica en las voces del numero A
	di			;9589
	push ix		;958a
	push bc			;958c
	push de			;958d
	push hl			;958e
	ld c,a			;958f
	ld a,(0e408h)		;9590   ; que voces suenan
	or c			;9593
	and 00fh		;9594
	ex af,af'			;9596   ; lo guarda en los de repuesto
	xor a			;9597
	ld (0e408h),a		;9598   ; que voces suenan
	ld a,c			;959b
	bit 3,a		;959c   ; una cuarta, de ruido, que nadie usa
	jp nz,pone_voces_4		;959e
	and 007h		;95a1   ; las tres voces
	rla			;95a3
	rla			;95a4
	rla			;95a5
pone_voces_2:
	ld e,a			;95a6
	ld a,007h		;95a7
	call 00096h		;95a9   ; BIOS RDPSG - Reads value from PSG-register
	or e			;95ac   ; el ruido, fuera
	ld e,a			;95ad
	ld a,007h		;95ae   ; que voces suenan, y cual lleva ruido
	call 00093h		;95b0   ; BIOS WRTPSG - Writes data to PSG-register
	ld b,004h		;95b3   ; cuatro voces posibles
	ld iy,0e400h		;95b5   ; por donde va cada voz
pone_voces_3:
	pop hl			;95b9
	rr c		;95ba   ; esta toca
	call c,prepara_una_voz		;95bc
	inc iy		;95bf
	inc iy		;95c1
	djnz pone_voces_3		;95c3
	ex af,af'			;95c5   ; y lo recupera
	ld (0e408h),a		;95c6   ; que voces suenan
	ei			;95c9
	ret			;95ca
pone_voces_4:
	ld a,038h		;95cb   ; todo sin ruido
	jr pone_voces_2		;95cd
prepara_una_voz:
	ld (iy+000h),l		;95cf   ; donde esta la voz, byte bajo
	ld (iy+001h),h		;95d2   ; donde esta la voz, byte alto
	ld a,004h		;95d5
	sub b			;95d7
	ld d,a			;95d8
	cp 003h		;95d9   ; la cuarta no tiene registros
	jp z,prepara_una_voz_2		;95db
	sla a		;95de
	ld e,000h		;95e0
	call 00093h		;95e2   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;95e5
	call 00093h		;95e6   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,d			;95e9
	add a,008h		;95ea
	ld e,008h		;95ec   ; volumen medio
	call 00093h		;95ee   ; BIOS WRTPSG - Writes data to PSG-register
prepara_una_voz_2:
	push hl			;95f1
	pop ix		;95f2
	ld de,00008h		;95f4   ; las repeticiones se apuntan detras
	add hl,de			;95f7
	ld (ix+002h),l		;95f8   ; las repeticiones abiertas, byte bajo
	ld (ix+003h),h		;95fb   ; las repeticiones abiertas, byte alto
	ld (ix+004h),001h		;95fe   ; lee la primera nota enseguida
	ld (ix+007h),000h		;9602   ; sin subir ni bajar
	ld (ix+005h),03ch		;9606   ; sesenta cuadros por nota
	ld (ix+006h),000h		;960a   ; la forma de la envolvente
	ld a,c			;960e
	bit 3,a		;960f   ; la cuarta
	ret nz			;9611
	ld (ix+008h),001h		;9612   ; la duracion, sin dividir
	ret			;9616
calla_voces:		; calla las voces del numero A
	di			;9617
	and 00fh		;9618   ; las cuatro
	ld d,a			;961a
	cpl			;961b   ; todas menos esas
	ld hl,0e408h		;961c   ; que voces suenan
	and (hl)			;961f   ; que voces suenan
	ld (hl),a			;9620   ; que voces suenan
	ld a,d			;9621
	bit 3,a		;9622   ; la cuarta
	jr nz,calla_la_cuarta		;9624
	ld a,008h		;9626
	ld e,000h		;9628   ; volumen cero
	rr d		;962a   ; la voz A
	call c,escribe_en_el_psg		;962c   ; escribe un registro del sonido y guarda copia
	inc a			;962f
	rr d		;9630   ; la voz B
	call c,escribe_en_el_psg		;9632   ; escribe un registro del sonido y guarda copia
	inc a			;9635
	rr d		;9636   ; la voz C
	call c,escribe_en_el_psg		;9638   ; escribe un registro del sonido y guarda copia
	ei			;963b
	ret			;963c
calla_la_cuarta:
	ld a,007h		;963d
	call lee_la_copia_del_psg		;963f
	or 038h		;9642   ; sin ruido
	ld e,a			;9644
	ld a,007h		;9645
	call escribe_en_el_psg		;9647   ; escribe un registro del sonido y guarda copia
	ei			;964a
	ret			;964b
voces_que_suenan:		; que voces siguen sonando
	ld a,(0e408h)		;964c   ; que voces suenan
	ret			;964f
interrupcion_del_sonido:
	di			;9650
	push af			;9651
	ld bc,00008h		;9652
	ld d,001h		;9655   ; la voz A
	ld ix,(0e400h)		;9657   ; por donde va cada voz
	call atiende_una_voz		;965b   ; avanza una voz
	ld bc,00209h		;965e
	ld d,002h		;9661   ; la voz B
	ld ix,(0e402h)		;9663   ; por donde va cada voz
	call atiende_una_voz		;9667   ; avanza una voz
	ld bc,0040ah		;966a
	ld d,004h		;966d   ; la voz C
	ld ix,(0e404h)		;966f   ; por donde va cada voz
	call atiende_una_voz		;9673   ; avanza una voz
	pop af			;9676
	ei			;9677
	ret			;9678
atiende_una_voz:		; avanza una voz
	ld a,(0e408h)		;9679   ; que voces suenan
	and d			;967c   ; esta callada
	ret z			;967d
	dec (ix+004h)		;967e   ; la nota no ha acabado
	ret nz			;9681
	inc (ix+004h)		;9682   ; lo que le queda a la nota
lee_la_partitura:
	ld l,(ix+000h)		;9685   ; por donde va la partitura, byte bajo
	ld h,(ix+001h)		;9688   ; por donde va la partitura, byte alto
	push hl			;968b
	pop iy		;968c
	ld a,(iy+000h)		;968e   ; el byte de la partitura
	cp 060h		;9691   ; hasta 5Fh, una nota
	jp c,toca_una_nota		;9693
	cp 070h		;9696   ; de 60h a 6Fh, el volumen
	jp c,pone_el_volumen		;9698
	cp 080h		;969b   ; de 70h a 7Fh, la forma de la envolvente; 80h, silencio
	jp c,pone_la_forma		;969d
	jp z,silencio		;96a0
	cp 082h		;96a3   ; lo que dura cada nota
	jp z,pone_la_duracion		;96a5
	cp 084h		;96a8   ; 83h, subir o bajar; 84h, el periodo de la envolvente
	jp c,pone_la_subida		;96aa
	jp z,pone_el_periodo		;96ad
	cp 08ah		;96b0   ; partir la duracion
	jp z,pone_la_particion		;96b2
	cp 08ch		;96b5   ; 8Bh, empieza una repeticion; 8Ch, acaba
	jp c,empieza_a_repetir		;96b7
	jp z,acaba_de_repetir		;96ba
	jp acaba_la_voz		;96bd
orden_siguiente:
	inc iy		;96c0
orden_siguiente_2:
	push iy		;96c2
	pop hl			;96c4
	ld (ix+000h),l		;96c5   ; por donde va la partitura, byte bajo
	ld (ix+001h),h		;96c8   ; por donde va la partitura, byte alto
	jp lee_la_partitura		;96cb
acaba_la_voz:
	ld a,c			;96ce
	ld e,000h		;96cf
	call escribe_en_el_psg		;96d1   ; escribe un registro del sonido y guarda copia
	ld a,d			;96d4
	bit 3,a		;96d5   ; la cuarta
	jr nz,acaba_la_cuarta		;96d7
acaba_la_voz_2:
	cpl			;96d9
	ld hl,0e408h		;96da   ; que voces suenan
	and (hl)			;96dd   ; que voces suenan
	ld (hl),a			;96de   ; que voces suenan
	ret			;96df
acaba_la_cuarta:
	ld a,007h		;96e0
	call lee_la_copia_del_psg		;96e2
	or 038h		;96e5   ; sin ruido
	ld e,a			;96e7
	ld a,007h		;96e8
	call escribe_en_el_psg		;96ea   ; escribe un registro del sonido y guarda copia
	ld a,d			;96ed
	jr acaba_la_voz_2		;96ee
toca_una_nota:
	add a,(ix+007h)		;96f0   ; subida o bajada
	call que_tono		;96f3   ; de la nota al tono, con doce por octava
	ld e,l			;96f6
	ld a,b			;96f7
	call escribe_en_el_psg		;96f8   ; escribe un registro del sonido y guarda copia
	ld e,h			;96fb
	inc a			;96fc
	call escribe_en_el_psg		;96fd   ; escribe un registro del sonido y guarda copia
lo_que_dura_la_nota:
	ld a,(ix+005h)		;9700   ; lo que dura cada nota
	ld e,(ix+008h)		;9703   ; en cuantas partes se divide
parte_la_duracion:
	dec e			;9706
	jr z,nota_puesta		;9707
	srl a		;9709   ; la mitad
	jr parte_la_duracion		;970b
nota_puesta:
	ld (ix+004h),a		;970d   ; lo que le queda a la nota
	ld e,(ix+006h)		;9710   ; la forma de la envolvente
	ld a,00dh		;9713   ; la envolvente empieza de nuevo
	call escribe_en_el_psg		;9715   ; escribe un registro del sonido y guarda copia
	inc iy		;9718
	push iy		;971a
	pop hl			;971c
	ld (ix+000h),l		;971d   ; por donde va la partitura, byte bajo
	ld (ix+001h),h		;9720   ; por donde va la partitura, byte alto
	ret			;9723
silencio:
	ld a,d			;9724
	bit 3,a		;9725   ; la cuarta
	jp nz,lo_que_dura_la_nota		;9727
	ld e,000h		;972a   ; tono cero
	ld a,b			;972c
	call escribe_en_el_psg		;972d   ; escribe un registro del sonido y guarda copia
	inc a			;9730
	call escribe_en_el_psg		;9731   ; escribe un registro del sonido y guarda copia
	jp lo_que_dura_la_nota		;9734
pone_el_volumen:
	sub 0c0h		;9737   ; de 0 a 15, mas 160 que no cuentan
	ld e,a			;9739
	ld a,c			;973a
	call escribe_en_el_psg		;973b   ; escribe un registro del sonido y guarda copia
	jp orden_siguiente		;973e
pone_la_duracion:
	inc iy		;9741
	ld a,(iy+000h)		;9743   ; el byte de la partitura
	ld (ix+005h),a		;9746   ; lo que dura cada nota
	jp orden_siguiente		;9749
pone_la_subida:
	inc iy		;974c
	ld a,(iy+000h)		;974e   ; el byte de la partitura
	ld (ix+007h),a		;9751   ; cuanto sube o baja
	jp orden_siguiente		;9754
pone_el_periodo:
	inc iy		;9757
	ld e,(iy+000h)		;9759   ; el byte de la partitura
	ld a,00bh		;975c   ; el periodo de la envolvente
	call escribe_en_el_psg		;975e   ; escribe un registro del sonido y guarda copia
	inc iy		;9761
	ld e,(iy+000h)		;9763   ; el byte de la partitura
	inc a			;9766
	call escribe_en_el_psg		;9767   ; escribe un registro del sonido y guarda copia
	jp orden_siguiente		;976a
pone_la_forma:
	sub 0d0h		;976d   ; de 0 a 15, mas 160 que no cuentan
	ld (ix+006h),a		;976f   ; la forma de la envolvente
	ld e,a			;9772
	ld a,00dh		;9773
	call escribe_en_el_psg		;9775   ; escribe un registro del sonido y guarda copia
	ld e,010h		;9778   ; el volumen lo lleva la envolvente
	ld a,c			;977a
	call escribe_en_el_psg		;977b   ; escribe un registro del sonido y guarda copia
	jp orden_siguiente		;977e
pone_la_particion:
	inc iy		;9781
	ld a,(iy+000h)		;9783   ; el byte de la partitura
	ld (ix+008h),a		;9786   ; en cuantas partes se divide
	jp orden_siguiente		;9789
empieza_a_repetir:
	push de			;978c
	inc iy		;978d
	ld a,(iy+000h)		;978f   ; el byte de la partitura
	or a			;9792   ; un cero: para siempre
	jp nz,empieza_a_repetir_2		;9793
	dec a			;9796   ; FFh
empieza_a_repetir_2:
	ld l,(ix+002h)		;9797   ; las repeticiones abiertas, byte bajo
	ld h,(ix+003h)		;979a   ; las repeticiones abiertas, byte alto
	inc iy		;979d
	push iy		;979f
	pop de			;97a1
	inc hl			;97a2
	ld (hl),e			;97a3
	inc hl			;97a4
	ld (hl),d			;97a5
	inc hl			;97a6
	ld (hl),a			;97a7
	ld (ix+002h),l		;97a8   ; las repeticiones abiertas, byte bajo
	ld (ix+003h),h		;97ab   ; las repeticiones abiertas, byte alto
	pop de			;97ae
	jp orden_siguiente_2		;97af
acaba_de_repetir:
	ld l,(ix+002h)		;97b2   ; las repeticiones abiertas, byte bajo
	ld h,(ix+003h)		;97b5   ; las repeticiones abiertas, byte alto
	ld a,(hl)			;97b8
	or a			;97b9   ; ya no quedan vueltas
	jp z,no_repite_mas		;97ba
	cp 0ffh		;97bd   ; para siempre
	jp z,otra_vuelta		;97bf
	dec a			;97c2
otra_vuelta:
	ld (hl),a			;97c3   ; una vuelta menos
	dec hl			;97c4
	ld a,(hl)			;97c5
	dec hl			;97c6
	ld l,(hl)			;97c7
	ld h,a			;97c8   ; y vuelve al principio de la repeticion
	push hl			;97c9
	pop iy		;97ca
	jp orden_siguiente_2		;97cc
no_repite_mas:
	dec hl			;97cf
	dec hl			;97d0
	dec hl			;97d1
	ld (ix+002h),l		;97d2   ; las repeticiones abiertas, byte bajo
	ld (ix+003h),h		;97d5   ; las repeticiones abiertas, byte alto
	jp orden_siguiente		;97d8
que_tono:		; de la nota al tono, con doce por octava
	push bc			;97db
	ld bc,0000ch		;97dc   ; doce notas
que_octava:
	cp c			;97df
	jp c,que_nota		;97e0
	sub c			;97e3
	inc b			;97e4
	jr que_octava		;97e5
que_nota:
	ld hl,0982ch		;97e7   ; notas
	sla a		;97ea   ; dos bytes por nota
	add a,l			;97ec
	ld l,a			;97ed
	ld a,000h		;97ee
	adc a,h			;97f0
	ld h,a			;97f1
	ld a,(hl)			;97f2   ; el tono de la octava mas grave
	inc hl			;97f3
	ld h,(hl)			;97f4
	ld l,a			;97f5
	ld a,b			;97f6
	ld c,000h		;97f7   ; lo que se vaya perdiendo
sube_de_octava:
	or a			;97f9
	jr z,redondea		;97fa
	rr h		;97fc   ; cada octava, la mitad de periodo
	rr l		;97fe
	rr c		;9800
	dec a			;9802   ; otra octava
	jr sube_de_octava		;9803
redondea:
	bit 7,c		;9805   ; lo que se ha perdido al dividir
	jr z,tono_listo		;9807
	inc hl			;9809
tono_listo:
	pop bc			;980a
	ret			;980b
pone_el_mezclador:		; enciende y apaga voces en el mezclador; no la llama nadie
	ex af,af'			;980c   ; lo guarda en los de repuesto
	ld a,007h		;980d   ; que voces suenan ahora
	call lee_la_copia_del_psg		;980f
	or d			;9812   ; las que se encienden
	ld e,a			;9813
	ld a,007h		;9814   ; otra vez el mezclador
	call escribe_en_el_psg		;9816   ; escribe un registro del sonido y guarda copia
	ex af,af'			;9819   ; y lo recupera
	ex af,af'			;981a   ; y lo recupera
	ld a,d			;981b
	cpl			;981c   ; y las que se apagan
	ld e,a			;981d
	ld a,007h		;981e   ; el mezclador, leido de la copia
	call lee_la_copia_del_psg		;9820
	and e			;9823
	ld e,a			;9824
	ld a,007h		;9825
	call escribe_en_el_psg		;9827   ; escribe un registro del sonido y guarda copia
	ex af,af'			;982a   ; y lo recupera
	ret			;982b

; ----------------------------------------------------------------------
; DATOS notas: Las doce notas de la octava mas grave, en palabras
;   0x982c..0x9844  (24 bytes)
DATA_notas:
	defb 05dh,00dh,09ch,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,002h,00ah,073h,009h,0ebh,008h	; 982c  ].....<.....s...
	defb 06bh,008h,0f2h,007h,080h,007h,014h,007h	; 983c  k.......

; ======================================================================
; CODIGO 0x9844..0x98c1  (125 bytes)
; ======================================================================


escribe_en_el_psg:		; escribe un registro del sonido y guarda copia
	push af			;9844
	push hl			;9845
	push de			;9846
	push bc			;9847
	call 00093h		;9848   ; BIOS WRTPSG - Writes data to PSG-register
	pop bc			;984b
	pop de			;984c
	pop hl			;984d
	pop af			;984e
	push hl			;984f
	push bc			;9850
	ld c,a			;9851
	ld b,000h		;9852
	ld hl,0e430h		;9854   ; copia de los registros del sonido
	add hl,bc			;9857   ; el de ese
	ld (hl),e			;9858   ; copia de los registros del sonido
	pop bc			;9859
	pop hl			;985a
	ret			;985b
lee_la_copia_del_psg:
	push hl			;985c
	push bc			;985d
	ld c,a			;985e
	ld b,000h		;985f
	ld hl,0e430h		;9861   ; copia de los registros del sonido
	add hl,bc			;9864   ; el de ese
	ld a,(hl)			;9865   ; copia de los registros del sonido
	pop bc			;9866
	pop hl			;9867
	ret			;9868

; ----------------------------------------------------------------------
; ===== RUIDOS SUELTOS =====
; ----------------------------------------------------------------------
toca_un_ruido:		; pone los catorce registros del PSG, del 13 al 0
	ld b,00dh		;9869   ; del 13
toca_un_ruido_2:
	ld a,b			;986b
	ld e,(hl)			;986c
	push bc			;986d
	push hl			;986e
	call 00093h		;986f   ; BIOS WRTPSG - Writes data to PSG-register
	pop hl			;9872
	pop bc			;9873
	inc hl			;9874
	dec b			;9875
	ld a,b			;9876
	cp 007h		;9877   ; el mezclador va aparte
	jr nz,toca_un_ruido_2		;9879
	call pone_el_mezclador_sin_tocar_los_puertos		;987b   ; pone las voces y respeta los dos puertos
	ld b,007h		;987e   ; y del 6 al 0
toca_un_ruido_3:
	ld a,b			;9880
	dec a			;9881   ; el registro
	ld e,(hl)			;9882   ; lo que lleva
	push bc			;9883
	push hl			;9884
	call 00093h		;9885   ; BIOS WRTPSG - Writes data to PSG-register
	pop hl			;9888
	pop bc			;9889
	inc hl			;988a
	djnz toca_un_ruido_3		;988b
	ret			;988d
pone_el_mezclador_sin_tocar_los_puertos:		; pone las voces y respeta los dos puertos
	ld a,(hl)			;988e
	ld b,03fh		;988f   ; las seis voces
	and b			;9891
	ld b,a			;9892
	push bc			;9893
	push hl			;9894
	ld a,007h		;9895   ; el mezclador
	call 00096h		;9897   ; BIOS RDPSG - Reads value from PSG-register
	ld b,0c0h		;989a   ; los dos puertos
	and b			;989c
	pop hl			;989d
	pop bc			;989e
	add a,b			;989f
	ld e,a			;98a0
	ld a,007h		;98a1   ; que voces suenan, y cual lleva ruido
	push hl			;98a3
	call 00093h		;98a4   ; BIOS WRTPSG - Writes data to PSG-register
	pop hl			;98a7
	inc hl			;98a8
	ld a,008h		;98a9
	ret			;98ab
silencio_total:		; los tres volumenes, a cero
	ld a,008h		;98ac   ; la voz A
	ld e,000h		;98ae
	call 00093h		;98b0   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,009h		;98b3   ; la voz B
	ld e,000h		;98b5
	call 00093h		;98b7   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00ah		;98ba   ; la voz C
	ld e,000h		;98bc
	jp 00093h		;98be   ; BIOS WRTPSG - Writes data to PSG-register

; ----------------------------------------------------------------------
; DATOS ruido_en_calma: Catorce registros, del 13 al 0: el planeo
;   0x98c1..0x98cf  (14 bytes)
DATA_ruido_en_calma:
	defb 000h,000h,000h,008h,008h,008h,030h,014h,000h,096h,000h,046h,000h,064h	; 98c1  ......0....F.d

; ----------------------------------------------------------------------
; DATOS ruido_repostar: Cargando combustible
;   0x98cf..0x98dd  (14 bytes)
DATA_ruido_repostar:
	defb 008h,002h,000h,010h,010h,010h,03ah,000h,000h,078h,000h,000h,000h,064h	; 98cf  ......:..x...d

; ----------------------------------------------------------------------
; DATOS ruido_choque: El golpe
;   0x98dd..0x98eb  (14 bytes)
DATA_ruido_choque:
	defb 001h,028h,000h,010h,010h,010h,007h,01eh,000h,000h,000h,000h,000h,000h	; 98dd  .(............

; ----------------------------------------------------------------------
; DATOS ruido_aterrizar: Las ruedas
;   0x98eb..0x98f9  (14 bytes)
DATA_ruido_aterrizar:
	defb 00eh,000h,001h,010h,010h,010h,030h,01eh,000h,046h,000h,046h,000h,046h	; 98eb  ......0..F.F.F

; ======================================================================
; CODIGO 0x98f9..0x9969  (112 bytes)
; ======================================================================


corrientes_que_suben:		; sobre el terreno alto el aire sube
	ld a,(0e008h)		;98f9   ; la linea del avion en el mapa
	ld d,a			;98fc
	ld a,(0e007h)		;98fd   ; la columna del avion en el mapa
	ld e,a			;9900
	call que_hay_en_el_mapa		;9901   ; el caracter del mapa en la linea D, columna E
	call que_altura_tiene		;9904   ; 0, llano; 1, bosque; 2, ladera del volcan; 3, su cima
	push af			;9907
	call azar		;9908   ; un numero al azar, de 0 a 15
	sra a		;990b   ; del 0 al 3
	sra a		;990d
	ld b,a			;990f
	pop af			;9910
	or a			;9911   ; terreno llano
	ret z			;9912
	cp b			;9913   ; cuanto mas suerte...
	ret nz			;9914
	dec a			;9915
	or a			;9916   ; sobre el bosque, solo una de cada tres
	jr nz,sube_con_la_corriente		;9917
	ld a,(0e047h)		;9919   ; cuenta de tres, sobre el bosque
	inc a			;991c
	ld (0e047h),a		;991d   ; cuenta de tres, sobre el bosque
	cp 003h		;9920   ; de esas veces
	ret c			;9922
	xor a			;9923
	ld (0e047h),a		;9924   ; cuenta de tres, sobre el bosque
sube_con_la_corriente:
	ld a,002h		;9927   ; la aguja
	ld (0e040h),a		;9929   ; la aguja del variometro: 1 sube, 2 corriente, 3 en tierra, 4 cae, 5 pica
	ld a,(0e00ah)		;992c   ; la altitud
	cp 0f0h		;992f   ; el techo
	ret nc			;9931
	add a,003h		;9932   ; tres mas de altitud
	ld (0e00ah),a		;9934   ; la altitud
	ret			;9937

; ----------------------------------------------------------------------
; ===== LAS PRUEBAS =====
; ----------------------------------------------------------------------
prueba_de_las_bombas:
	call cae_la_bomba		;9938   ; cae cinco de altitud y avanza un caracter por vuelta
	ld a,(0e053h)		;993b   ; los blancos alcanzados
	ld b,a			;993e
	ld a,005h		;993f   ; cinco blancos
	sub b			;9941
	call escribe_la_que_falta		;9942   ; escribe cuantos faltan
	ld a,(0e04fh)		;9945   ; la bomba: FFh, cayendo; otra cosa, la explosion
	or a			;9948   ; todavia dura la explosion
	jr nz,$+33		;9949
	ld a,(0e04ah)		;994b   ; la bomba ha dado en el blanco
	or a			;994e   ; no ha dado
	jp z,quita_la_bomba		;994f
	xor a			;9952
	ld (0e04ah),a		;9953   ; la bomba ha dado en el blanco
	ld a,(0e053h)		;9956   ; los blancos alcanzados
	inc a			;9959
	ld (0e053h),a		;995a   ; los blancos alcanzados
	ld b,a			;995d
	ld a,005h		;995e   ; los que faltan
	sub b			;9960
	or a			;9961   ; ya no queda ninguno: prueba superada
	ret nz			;9962
	call apunta_los_puntos		;9963   ; guarda el tiempo y los puntos de la prueba
	jp prueba_superada		;9966   ; ensena los puntos y pasa a la prueba siguiente

; ----------------------------------------------------------------------
; DATOS vuelta_de_mas_3: Un RET al que no llega nadie
;   0x9969..0x996a  (1 bytes)
DATA_vuelta_de_mas_3:
	defb 0c9h	; 9969

; ======================================================================
; CODIGO 0x996a..0x9a1a  (176 bytes)
; ======================================================================


dibuja_la_bomba:
	ld a,(0e04ch)		;996a   ; la linea de la bomba
	ld b,a			;996d
	ld a,(0e006h)		;996e   ; la linea del mapa arriba de la pantalla
	cp b			;9971   ; fuera de la pantalla, por arriba
	jp nc,quita_la_bomba		;9972
	add a,00fh		;9975   ; dieciseis lineas
	cp b			;9977   ; por abajo
	jp c,quita_la_bomba		;9978
	ld a,(0e04bh)		;997b   ; la columna de la bomba
	ld b,a			;997e
	ld a,(0e005h)		;997f   ; la columna del mapa a la izquierda de la pantalla
	cp b			;9982   ; por la izquierda
	jp nc,quita_la_bomba		;9983
	add a,017h		;9986   ; 24 columnas
	cp b			;9988   ; por la derecha
	jp c,quita_la_bomba		;9989
	ld a,(0e006h)		;998c   ; la linea del mapa arriba de la pantalla
	ld b,a			;998f
	ld a,(0e04ch)		;9990   ; la linea de la bomba
	sub b			;9993
	sla a		;9994   ; por ocho: de caracteres a puntos
	sla a		;9996
	sla a		;9998
	ld hl,03b30h		;999a
	call 0004dh		;999d   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e005h)		;99a0   ; la columna del mapa a la izquierda de la pantalla
	ld b,a			;99a3
	ld a,(0e04bh)		;99a4   ; la columna de la bomba
	sub b			;99a7
	sla a		;99a8   ; por ocho: de caracteres a puntos
	sla a		;99aa
	sla a		;99ac
	ld hl,03b31h		;99ae
	call 0004dh		;99b1   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,03b33h		;99b4
	ld a,(0e04fh)		;99b7   ; la bomba: FFh, cayendo; otra cosa, la explosion
	cp 0ffh		;99ba   ; cayendo
	jr z,bomba_negra		;99bc
	ld a,(0e04ah)		;99be   ; la bomba ha dado en el blanco
	and a			;99c1   ; ha dado en el blanco
	jr nz,quita_la_bomba		;99c2
	ld a,00fh		;99c4   ; la explosion, en blanco
	jr pone_la_bomba		;99c6
bomba_negra:
	ld a,001h		;99c8   ; cayendo, en negro
pone_la_bomba:
	call 0004dh		;99ca   ; BIOS WRTVRM - Writes data in VRAM
	ld a,00ch		;99cd   ; el dibujo de la bomba
	ld hl,03b32h		;99cf
	call 0004dh		;99d2   ; BIOS WRTVRM - Writes data in VRAM
	ret			;99d5
quita_la_bomba:
	ld a,0d1h		;99d6   ; fuera de la pantalla
	ld hl,03b30h		;99d8
	call 0004dh		;99db   ; BIOS WRTVRM - Writes data in VRAM
	ret			;99de
lo_propio_de_cada_prueba:		; lo propio de cada prueba
	ld a,(0db10h)		;99df   ; que prueba es: 0 POINT CHECK, 1 LANDING, 2 SHOOTING, 3 FLYING TIME
	cp 001h		;99e2   ; los puntos de control, o los aeropuertos
	jp c,prueba_de_los_puntos		;99e4
	jp z,prueba_de_los_aeropuertos		;99e7
	cp 003h		;99ea   ; las bombas
	jp c,prueba_de_las_bombas		;99ec
	ret			;99ef
que_hay_en_el_mapa:		; el caracter del mapa en la linea D, columna E
	ld h,d			;99f0
	push de			;99f1
	ld e,036h		;99f2   ; 54 por linea
	call multiplica		;99f4   ; multiplica H por E
	ex de,hl			;99f7
	ld hl,0c000h		;99f8   ; el mapa, 54 por 108
	add hl,de			;99fb
	pop de			;99fc
	ld d,000h		;99fd
	add hl,de			;99ff
	ld a,(hl)			;9a00   ; el mapa, 54 por 108 caracteres
	ret			;9a01
que_altura_tiene:		; 0, llano; 1, bosque; 2, ladera del volcan; 3, su cima
	ld hl,09a1ah		;9a02   ; terreno alto
	ld bc,0001eh		;9a05   ; treinta caracteres
	push hl			;9a08
	cpir		;9a09   ; mira si esta en la lista
	pop de			;9a0b
	ld a,c			;9a0c
	or a			;9a0d   ; no es ninguno de ellos
	ret z			;9a0e
	and a			;9a0f
	sbc hl,de		;9a10
	ld e,00ah		;9a12   ; de diez en diez
	call divide		;9a14   ; divide HL entre E
	ld a,h			;9a17
	inc a			;9a18
	ret			;9a19

; ----------------------------------------------------------------------
; DATOS terreno_alto: Treinta caracteres, en tres grupos de diez: bosque,
;   ladera del volcan y su cima
;   0x9a1a..0x9a38  (30 bytes)
DATA_terreno_alto:
	defb 03dh,03eh,046h,05ah,05bh,0b7h,0b8h,0b9h,0bah,00ah,0dah,0ddh,0e1h,0e2h,0e5h,0e9h	; 9a1a  =>FZ[...........
	defb 0eah,0edh,0efh,0f0h,0dbh,0dch,0dfh,0e0h,0e3h,0e4h,0e6h,0e7h,0ebh,0eeh	; 9a2a  ..............

; ======================================================================
; CODIGO 0x9a38..0x9ba0  (360 bytes)
; ======================================================================


cambia_el_mapa:		; pone un caracter en el mapa
	ld hl,0bfcah		;9a38   ; una linea antes de C000h
	ld de,00036h		;9a3b   ; 54 por linea
	inc b			;9a3e
cambia_el_mapa_2:
	add hl,de			;9a3f
	djnz cambia_el_mapa_2		;9a40
	add hl,bc			;9a42
	ld (hl),a			;9a43
	ret			;9a44
prueba_de_los_puntos:
	ld a,(0e037h)		;9a45   ; los puntos de control que faltan
	or a			;9a48   ; ya estan los cinco: a la gasolinera
	jp z,quita_el_punto		;9a49
	ld a,(0e046h)		;9a4c   ; los puntos de control pasados
	ld b,a			;9a4f
	ld a,005h		;9a50   ; cinco
	sub b			;9a52
	ld (0e037h),a		;9a53   ; los puntos de control que faltan
	call escribe_la_que_falta		;9a56   ; escribe cuantos faltan
	ld a,(0e032h)		;9a59   ; por donde hay que cruzar el punto de control
	ld b,a			;9a5c
	cp 002h		;9a5d   ; 0 y 1, con la linea al este; 2 y 3, al oeste
	jr c,punto_de_este_lado		;9a5f
	ld a,004h		;9a61   ; el dibujo de este lado
	ld (0e034h),a		;9a63   ; el dibujo del punto de control
	ld a,b			;9a66
	cp 003h		;9a67   ; el color dice en que sentido
	jr z,punto_gris		;9a69
	jr punto_magenta		;9a6b
punto_de_este_lado:
	ld a,000h		;9a6d   ; el otro dibujo
	ld (0e034h),a		;9a6f   ; el dibujo del punto de control
	ld a,b			;9a72
	cp 001h		;9a73   ; el color dice en que sentido
	jr z,punto_gris		;9a75
punto_magenta:
	ld a,00dh		;9a77   ; magenta
	ld (0e035h),a		;9a79   ; el color del punto de control
	jr mira_si_lo_cruza		;9a7c
punto_gris:
	ld a,00eh		;9a7e   ; gris
	ld (0e035h),a		;9a80   ; el color del punto de control
mira_si_lo_cruza:
	call dibuja_el_punto		;9a83   ; dibuja el punto de control, si se ve
	ld a,(0e008h)		;9a86   ; la linea del avion en el mapa
	ld d,a			;9a89
	ld a,(0e007h)		;9a8a   ; la columna del avion en el mapa
	ld e,a			;9a8d
	ld a,(0e031h)		;9a8e   ; la linea del punto de control
	cp d			;9a91   ; no esta en su linea
	ret nz			;9a92
	ld a,(0e030h)		;9a93   ; la columna del punto de control
	ld b,a			;9a96
	ld a,(0e032h)		;9a97   ; por donde hay que cruzar el punto de control
	ld c,a			;9a9a
	cp 002h		;9a9b   ; de que lado es
	jr nc,mira_si_lo_cruza_2		;9a9d
	ld a,b			;9a9f
	add a,004h		;9aa0   ; cuatro columnas de ancho
	cp e			;9aa2   ; demasiado a la derecha
	ret c			;9aa3
	ld a,b			;9aa4
	cp e			;9aa5   ; justo encima del poste: se pierde
	jr z,punto_siguiente		;9aa6
	ret nc			;9aa8
	ld a,c			;9aa9
	or a			;9aaa   ; por donde hay que cruzar
	jr z,hay_que_ir_al_norte		;9aab
	jr hay_que_ir_al_sur		;9aad
mira_si_lo_cruza_2:
	ld a,b			;9aaf
	sub 005h		;9ab0   ; cinco columnas de ancho
	cp e			;9ab2   ; demasiado a la izquierda
	ret nc			;9ab3
	ld a,b			;9ab4
	cp e			;9ab5   ; justo encima del poste: se pierde
	jp z,punto_siguiente		;9ab6
	ret c			;9ab9
	ld a,c			;9aba
	cp 002h		;9abb   ; por donde hay que cruzar
	jr z,hay_que_ir_al_norte		;9abd
	jr hay_que_ir_al_sur		;9abf
hay_que_ir_al_norte:
	ld a,(0e009h)		;9ac1   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	cp 001h		;9ac4   ; norte
	jr z,punto_pasado		;9ac6
	ret			;9ac8
hay_que_ir_al_sur:
	ld a,(0e009h)		;9ac9   ; hacia donde vuela: 1 norte, 3 este, 5 sur, 7 oeste
	cp 005h		;9acc   ; sur
	jr z,punto_pasado		;9ace
	ret			;9ad0
punto_pasado:
	call toca_la_del_punto		;9ad1   ; toca la musiquilla del punto
	ld a,(0e046h)		;9ad4   ; los puntos de control pasados
	inc a			;9ad7
	ld (0e046h),a		;9ad8   ; los puntos de control pasados
punto_siguiente:
	call quita_el_punto		;9adb
	ld a,(0e033h)		;9ade   ; cual de los nueve sitios toca
	inc a			;9ae1
	ld (0e033h),a		;9ae2   ; cual de los nueve sitios toca
	cp 00ah		;9ae5   ; nueve sitios
	jr nz,punto_siguiente_2		;9ae7
	ld a,001h		;9ae9   ; y otra vez el primero
	ld (0e033h),a		;9aeb   ; cual de los nueve sitios toca
punto_siguiente_2:
	dec a			;9aee
	sla a		;9aef
	ld e,a			;9af1
	xor a			;9af2
	ld d,a			;9af3
	ld hl,09ba0h		;9af4   ; sitios de los puntos
	add hl,de			;9af7   ; el que toca
	ld a,(hl)			;9af8
	ld (0e030h),a		;9af9   ; la columna del punto de control
	inc hl			;9afc
	ld a,(hl)			;9afd
	ld (0e031h),a		;9afe   ; la linea del punto de control
	call azar		;9b01   ; un numero al azar, de 0 a 15
	sra a		;9b04   ; del 0 al 3
	sra a		;9b06
	ld (0e032h),a		;9b08   ; por donde hay que cruzar el punto de control
	ret			;9b0b
dibuja_el_punto:		; dibuja el punto de control, si se ve
	ld a,(0e037h)		;9b0c   ; los puntos de control que faltan
	or a			;9b0f   ; no queda ninguno
	jr z,quita_el_punto		;9b10
	ld a,(0e031h)		;9b12   ; la linea del punto de control
	ld b,a			;9b15
	ld a,(0e006h)		;9b16   ; la linea del mapa arriba de la pantalla
	cp b			;9b19   ; por arriba
	jp nc,quita_el_punto		;9b1a
	add a,00fh		;9b1d   ; dieciseis lineas
	cp b			;9b1f   ; por abajo
	jp c,quita_el_punto		;9b20
	ld a,(0e030h)		;9b23   ; la columna del punto de control
	ld b,a			;9b26
	ld a,(0e005h)		;9b27   ; la columna del mapa a la izquierda de la pantalla
	cp b			;9b2a   ; por la izquierda
	jp nc,quita_el_punto		;9b2b
	add a,017h		;9b2e   ; 24 columnas
	cp b			;9b30   ; por la derecha
	jp c,quita_el_punto		;9b31
	ld a,(0e006h)		;9b34   ; la linea del mapa arriba de la pantalla
	ld b,a			;9b37
	ld a,(0e031h)		;9b38   ; la linea del punto de control
	sub b			;9b3b
	sla a		;9b3c   ; por ocho: de caracteres a puntos
	sla a		;9b3e
	sla a		;9b40
	ld hl,03b50h		;9b42
	call 0004dh		;9b45   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e005h)		;9b48   ; la columna del mapa a la izquierda de la pantalla
	ld b,a			;9b4b
	ld a,(0e030h)		;9b4c   ; la columna del punto de control
	sub b			;9b4f
	sla a		;9b50   ; por ocho: de caracteres a puntos
	sla a		;9b52
	sla a		;9b54
	ld hl,03b51h		;9b56
	call 0004dh		;9b59   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e034h)		;9b5c   ; el dibujo del punto de control
	ld hl,03b52h		;9b5f
	call 0004dh		;9b62   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0e035h)		;9b65   ; el color del punto de control
	ld hl,03b53h		;9b68
	call 0004dh		;9b6b   ; BIOS WRTVRM - Writes data in VRAM
	ret			;9b6e
quita_el_punto:
	ld a,0d1h		;9b6f   ; fuera de la pantalla
	ld hl,03b50h		;9b71
	call 0004dh		;9b74   ; BIOS WRTVRM - Writes data in VRAM
	ret			;9b77
toca_la_del_punto:		; toca la musiquilla del punto
	ld a,007h		;9b78   ; las tres voces
	call calla_voces		;9b7a   ; calla las voces del numero A
	ld hl,0bfdbh		;9b7d
	ld de,0bfe7h		;9b80
	ld bc,0bff3h		;9b83
	ld (0e0a0h),hl		;9b86   ; la musica de la voz A
	ld (0e0c0h),de		;9b89   ; la musica de la voz B
	ld (0e0e0h),bc		;9b8d   ; la musica de la voz C
	ld hl,0e0a0h		;9b91   ; la musica de la voz A
	ld de,0e0c0h		;9b94   ; la musica de la voz B
	ld bc,0e0e0h		;9b97   ; la musica de la voz C
	ld a,007h		;9b9a   ; las tres voces
	call pone_voces		;9b9c   ; pone musica en las voces del numero A
	ret			;9b9f

; ----------------------------------------------------------------------
; DATOS sitios_de_los_puntos: Nueve sitios: columna y linea
;   0x9ba0..0x9bb2  (18 bytes)
DATA_sitios_de_los_puntos:
	defb 01ah,063h,009h,01dh,02ah,008h,029h,044h,00ah,064h,01eh,045h,018h,037h,02ah,051h	; 9ba0  .c..*.)D.d.E.7*Q
	defb 00dh,03eh	; 9bb0

; ======================================================================
; CODIGO 0x9bb2..0x9c18  (102 bytes)
; ======================================================================


prueba_de_los_aeropuertos:
	ld a,(0e049h)		;9bb2   ; los aeropuertos que faltan
	or a			;9bb5   ; ya estan puestas las letras
	jr nz,prueba_de_los_aeropuertos_2		;9bb6
	ld a,004h		;9bb8   ; cuatro
	ld (0e049h),a		;9bba   ; los aeropuertos que faltan
	ld b,004h		;9bbd   ; las cuatro letras
	ld hl,09c18h		;9bbf   ; letras de los aeropuertos
pone_las_letras:
	push bc			;9bc2
	ld b,(hl)			;9bc3   ; la linea
	inc hl			;9bc4
	ld c,(hl)			;9bc5   ; la columna
	inc hl			;9bc6
	ld a,(hl)			;9bc7   ; y la letra
	inc hl			;9bc8
	push hl			;9bc9
	call cambia_el_mapa		;9bca   ; pone un caracter en el mapa
	pop hl			;9bcd
	pop bc			;9bce
	djnz pone_las_letras		;9bcf
prueba_de_los_aeropuertos_2:
	ld a,(0e049h)		;9bd1   ; los aeropuertos que faltan
	push af			;9bd4
	call escribe_la_que_falta		;9bd5   ; escribe cuantos faltan
	pop af			;9bd8
	ld b,a			;9bd9
	ld a,004h		;9bda   ; en orden: A, B, C y D
	sub b			;9bdc
	sla a		;9bdd
	ld e,a			;9bdf
	ld d,000h		;9be0
	ld hl,09c24h		;9be2   ; orden de los aeropuertos
	add hl,de			;9be5   ; el que toca
	ld b,(hl)			;9be6
	inc hl			;9be7
	ld c,(hl)			;9be8
	ld a,(0e025h)		;9be9   ; esta volando
	or a			;9bec   ; volando no cuenta
	ret nz			;9bed
	ld a,(0e008h)		;9bee   ; la linea del avion en el mapa
	cp b			;9bf1   ; no es su linea
	jr nz,no_es_este		;9bf2
	ld a,(0e007h)		;9bf4   ; la columna del avion en el mapa
	cp c			;9bf7   ; ni su columna
	jr nz,no_es_este		;9bf8
	jr aeropuerto_alcanzado		;9bfa
no_es_este:
	xor a			;9bfc
	ld (0e055h),a		;9bfd   ; esta en el aeropuerto que tocaba
	ret			;9c00
aeropuerto_alcanzado:
	ld a,001h		;9c01
	ld (0e055h),a		;9c03   ; esta en el aeropuerto que tocaba
	call toca_la_del_punto		;9c06   ; toca la musiquilla del punto
	ld a,(0e049h)		;9c09   ; los aeropuertos que faltan
	dec a			;9c0c
	ld (0e049h),a		;9c0d   ; los aeropuertos que faltan
	or a			;9c10   ; aun quedan
	ret nz			;9c11
	call apunta_los_puntos		;9c12   ; guarda el tiempo y los puntos de la prueba
	jp prueba_superada		;9c15   ; ensena los puntos y pasa a la prueba siguiente

; ----------------------------------------------------------------------
; DATOS letras_de_los_aeropuertos: Linea, columna y letra: A, D, B y C
;   0x9c18..0x9c24  (12 bytes)
DATA_letras_de_los_aeropuertos:
	defb 03dh,012h,000h,021h,00eh,002h,04bh,007h,014h,05bh,01fh,001h	; 9c18  =..!..K..[..

; ----------------------------------------------------------------------
; DATOS orden_de_los_aeropuertos: Linea y columna de A, B, C y D
;   0x9c24..0x9c2c  (8 bytes)
DATA_orden_de_los_aeropuertos:
	defb 03dh,012h,04bh,007h,05bh,01fh,021h,00eh	; 9c24  =.K.[.!.

; ----------------------------------------------------------------------
; DATOS bloques: Sesenta bloques de 6 por 6 caracteres
;   0x9c2c..0xa49c  (2160 bytes)
DATA_bloques:
	defb 03dh,03eh,03dh,046h,03dh,05bh,03eh,03dh,046h,03dh,03eh,03dh,03dh,03eh,03dh,05ah	; 9c2c  =>=F=[>=F=>==>=Z
	defb 03dh,05bh,03eh,03dh,05ah,03dh,046h,03dh,03dh,05ah,03dh,05ah,03dh,05bh,03eh,03dh	; 9c3c  =[>=Z=F==Z=Z=[>=
	defb 05bh,03dh,05bh,05bh,03ah,03ah,03ah,03ah,03bh,07dh,0d4h,03dh,03dh,0d4h,0d4h,03ch	; 9c4c  [=[[::::;}.==..<
	defb 0d4h,03dh,03dh,03dh,0d4h,03fh,0a8h,0a8h,0a8h,0a8h,0d1h,0d4h,0aah,0aah,0aah,0aah	; 9c5c  .===.?..........
	defb 0d1h,0d4h,0d5h,0abh,0d0h,0d5h,0d4h,040h,0d4h,0abh,0d2h,0d3h,0d4h,041h,0d4h,0abh	; 9c6c  .......@.....A..
	defb 0afh,0aeh,0d1h,042h,0d4h,0d3h,0d3h,0aeh,0d1h,042h,0d4h,0abh,0afh,0aeh,0d1h,042h	; 9c7c  ...B.....B.....B
	defb 0afh,0abh,0d0h,0d5h,0d4h,043h,0d4h,040h,044h,044h,044h,0c3h,0d4h,03fh,03bh,07bh	; 9c8c  .....C.@DDD..?;{
	defb 07eh,07dh,0d4h,0d4h,0d4h,045h,03ch,0c3h,0d4h,0d4h,03dh,0d4h,045h,0c3h,0d4h,03dh	; 9c9c  ~}...E<...=.E..=
	defb 0d4h,05bh,0d4h,079h,0d4h,0d4h,05bh,0d4h,040h,079h,0d4h,03dh,0d4h,047h,044h,0c3h	; 9cac  .[.y..[.@y.=.GD.
	defb 0d4h,03dh,03eh,049h,04bh,042h,0d4h,046h,04ah,050h,0c2h,043h,0d4h,03dh,04eh,04fh	; 9cbc  .=>IKB.FJP.C.=NO
	defb 048h,04ch,0d4h,03dh,0d4h,047h,04ch,079h,0d4h,0d4h,040h,079h,0c3h,0c3h,04dh,044h	; 9ccc  HL.=.GLy..@y..MD
	defb 04ch,079h,0c3h,07dh,062h,085h,085h,085h,085h,085h,062h,082h,036h,096h,03dh,036h	; 9cdc  Ly.}b.....b.6.=6
	defb 062h,03dh,066h,096h,086h,087h,088h,086h,087h,06fh,088h,089h,07fh,088h,070h,080h	; 9cec  b=f......o....p.
	defb 07fh,080h,080h,07fh,080h,07fh,080h,07fh,0b9h,0b8h,0b7h,0b0h,0aeh,0d1h,0bah,0b6h	; 9cfc  ................
	defb 0b1h,0b2h,0aeh,034h,0bah,0b5h,0b3h,0b4h,0aeh,0d1h,0bah,0b0h,0afh,0afh,0aeh,034h	; 9d0c  ...4...........4
	defb 0afh,0afh,0d2h,0d3h,0aeh,0d1h,089h,09eh,0ach,0adh,0aeh,034h,09ch,09dh,0abh,0d0h	; 9d1c  ...........4....
	defb 0d5h,0d4h,0a7h,0a6h,0abh,0d1h,0d4h,034h,0a7h,0a6h,0abh,0d2h,0d3h,0d3h,0a8h,0a8h	; 9d2c  .......4........
	defb 0a9h,0a8h,0a8h,0a8h,0d6h,0aah,0aah,0aah,0aah,0aah,0aeh,0d0h,0d5h,0d5h,0d5h,034h	; 9d3c  ...............4
	defb 0abh,0d2h,0d3h,0d3h,0d3h,0d3h,0abh,0bbh,0bbh,0bch,0bdh,0c2h,0a6h,0a7h,0a6h,0bfh	; 9d4c  ................
	defb 0beh,0c2h,0a6h,0a7h,0a6h,0b7h,0c0h,0c2h,0a6h,0a7h,0a6h,0a7h,0c1h,06dh,0a6h,0a7h	; 9d5c  .............m..
	defb 0a6h,0c1h,06dh,06dh,0a6h,0a7h,0c1h,06dh,06dh,06dh,097h,0a7h,09fh,075h,06dh,06dh	; 9d6c  ..mm...mmm...umm
	defb 078h,0a0h,0a6h,09fh,0a2h,0a2h,09ah,0a3h,0a6h,0a7h,0a6h,0a7h,0a1h,0a7h,0a6h,0a7h	; 9d7c  x...............
	defb 0a6h,0a7h,078h,097h,0a6h,0a7h,0a4h,0a5h,062h,078h,0a0h,0a6h,0a7h,0a6h,062h,0c3h	; 9d8c  ..x.....bx....b.
	defb 098h,0a6h,0a7h,0a6h,088h,07dh,0c3h,098h,0a7h,0a6h,080h,088h,07dh,0c3h,098h,0a6h	; 9d9c  .....}......}...
	defb 07fh,080h,088h,07dh,0c3h,098h,080h,07fh,080h,088h,083h,088h,07fh,080h,062h,09ah	; 9dac  ...}..........b.
	defb 0a3h,09ch,085h,09dh,09ch,09bh,0a7h,0a7h,0c3h,097h,0a7h,0a6h,0a7h,0a6h,078h,09bh	; 9dbc  ..............x.
	defb 0a8h,0a8h,0a8h,0a8h,0c3h,0a0h,0aah,0aah,0aah,0aah,078h,098h,0a7h,0a6h,0a7h,0a6h	; 9dcc  ..........x.....
	defb 07dh,0c3h,09eh,098h,0a7h,0a6h,088h,07dh,07eh,078h,098h,0a6h,080h,088h,07dh,078h	; 9ddc  }......}~x....}x
	defb 09bh,0a6h,07fh,080h,088h,0c3h,0a0h,0a6h,080h,07fh,080h,088h,098h,0a6h,07fh,080h	; 9dec  ................
	defb 07fh,062h,0c3h,098h,07fh,080h,062h,07dh,0a1h,0a7h,080h,07fh,080h,088h,07dh,0a1h	; 9dfc  .b....b}......}.
	defb 07fh,080h,07fh,080h,088h,07dh,080h,07fh,080h,07fh,080h,088h,07fh,080h,07fh,080h	; 9e0c  .....}..........
	defb 07fh,080h,080h,07fh,080h,07fh,080h,07fh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh	; 9e1c  ........mmmmmmmm
	defb 06dh,06dh,06dh,06dh,0a2h,0a2h,0a2h,09fh,06dh,06dh,0a6h,0a7h,0a6h,0a7h,09fh,0a2h	; 9e2c  mmmm....mm......
	defb 0a5h,09eh,099h,099h,0a5h,0a5h,064h,064h,06fh,070h,06fh,070h,05dh,05eh,05dh,05ch	; 9e3c  ......ddopop]^]\
	defb 05eh,05dh,0b6h,092h,092h,094h,092h,093h,0b5h,075h,08fh,06dh,06dh,06dh,0b0h,075h	; 9e4c  ^].......u.mmm.u
	defb 06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh	; 9e5c  mmmmmmmmmmmmmmmm
	defb 06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,0a2h,0a2h	; 9e6c  mmmmmmmmmmmmmm..
	defb 06dh,06dh,0a2h,0a2h,0a6h,09fh,0a2h,0a2h,09eh,099h,09eh,099h,09eh,0a5h,064h,06fh	; 9e7c  mm............do
	defb 064h,070h,06fh,088h,066h,0c7h,07dh,0ceh,0c3h,07dh,0c4h,0c3h,07dh,0cdh,0c3h,0c8h	; 9e8c  dpo.f.}..}..}...
	defb 0c6h,0c3h,0c3h,0c3h,0c8h,06dh,06dh,0c6h,0c3h,0c8h,06dh,06dh,06dh,06dh,0afh,075h	; 9e9c  .....mm...mmmm.u
	defb 06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,065h,065h,0c5h,0cbh,065h,065h,066h,0c4h	; 9eac  mmmmmmmmee..eef.
	defb 0c3h,0c3h,0cah,0cbh,0c4h,0c3h,0c3h,0c3h,0c3h,0cah,0c6h,0c3h,0c3h,0c3h,0c3h,0c8h	; 9ebc  ................
	defb 0c4h,0c3h,0c3h,0c3h,0c9h,06dh,0c6h,0c3h,0c3h,0cfh,0c8h,06dh,0d9h,0a6h,0d8h,0c3h	; 9ecc  .....m.....m....
	defb 07dh,07eh,06dh,0d9h,0a7h,0d7h,0c3h,07dh,0a2h,0a2h,0d9h,0a6h,0d7h,07eh,09eh,099h	; 9edc  }~m....}.....~..
	defb 0a4h,0a5h,0a5h,078h,06fh,070h,06fh,088h,083h,088h,07fh,080h,07fh,080h,07fh,080h	; 9eec  ...xopo.........
	defb 0d9h,0a6h,0a4h,0a5h,07dh,07eh,0d9h,0d8h,0c3h,07dh,07eh,07dh,06dh,0d9h,0d8h,07eh	; 9efc  ....}~...}~}m..~
	defb 07dh,07eh,06dh,0d9h,0d8h,0c3h,07eh,07dh,06dh,06dh,0d9h,0d7h,0c3h,07eh,06dh,06dh	; 9f0c  }~m...~}mm...~mm
	defb 0a4h,0a5h,0c3h,07dh,0a4h,0a5h,0c3h,07dh,07eh,07dh,0d7h,0c3h,07dh,07eh,07dh,07eh	; 9f1c  ...}...}~}..}~}~
	defb 0d9h,0d8h,0c3h,07dh,07eh,07dh,0d9h,0d8h,0c3h,07eh,07dh,07eh,0d9h,0a6h,0d7h,0c3h	; 9f2c  ...}~}...~}~....
	defb 07eh,07dh,0d9h,0a6h,0a7h,0d7h,0c3h,07eh,062h,0a1h,0a7h,0a6h,0a7h,0a6h,062h,0c3h	; 9f3c  ~}.....~b.....b.
	defb 098h,0a6h,0a7h,0a6h,080h,088h,098h,0a6h,0a7h,0a6h,07fh,062h,098h,0a6h,0a7h,0a6h	; 9f4c  ...........b....
	defb 062h,0c3h,098h,0a6h,0a7h,0a6h,062h,09bh,0a3h,0a6h,0a7h,0a6h,098h,0a6h,0a7h,0a6h	; 9f5c  b.....b.........
	defb 0a7h,0f4h,09bh,0a6h,0a7h,0a6h,0a7h,0f3h,0a3h,0a6h,0a7h,0a6h,0a7h,0f3h,098h,0a6h	; 9f6c  ................
	defb 0a7h,0a6h,0a7h,0f3h,098h,0a6h,0a7h,0a6h,0a7h,0f2h,078h,098h,0a7h,0a6h,0a7h,0f1h	; 9f7c  ..........x.....
	defb 080h,07fh,088h,083h,088h,0c3h,07fh,080h,064h,085h,0c3h,09dh,080h,07fh,062h,0c3h	; 9f8c  ........d.....b.
	defb 09ch,0a6h,07fh,062h,0c3h,09bh,0a7h,0a6h,080h,062h,09dh,0a6h,0a7h,0a6h,062h,09dh	; 9f9c  ...b.....b....b.
	defb 0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h	; 9fac  ................
	defb 0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h	; 9fbc  ................
	defb 0a7h,0a6h,0f5h,0f6h,0f6h,0f7h,0f8h,0f8h,0dah,0dbh,0dch,0dch,0efh,0ddh,0e1h,0e0h	; 9fcc  ................
	defb 0dbh,0dch,0ebh,0edh,0e2h,0dbh,0e3h,0e4h,0dfh,0e5h,0e2h,0e2h,0e7h,0e6h,0dfh,0e5h	; 9fdc  ................
	defb 0e2h,0eeh,0e5h,0e5h,0e5h,0e5h,0deh,0f0h,0e5h,0e5h,0e9h,0eah,0a7h,0a6h,0feh,0ffh	; 9fec  ................
	defb 0eah,0fah,0f7h,0f7h,0f8h,0feh,0fah,0fah,034h,03dh,034h,03dh,034h,03dh,03dh,034h	; 9ffc  ........4=4=4==4
	defb 03dh,034h,03dh,05ah,034h,03dh,034h,03dh,0adh,0adh,03dh,034h,03dh,034h,0aeh,0d1h	; a00c  =4=Z4=4=..=4=4..
	defb 07fh,080h,07fh,080h,07fh,080h,064h,07fh,080h,07fh,080h,07fh,09ch,07ch,07fh,080h	; a01c  ......d......|..
	defb 07fh,080h,0a7h,0d7h,07ch,07fh,080h,07fh,0a7h,0a6h,09ch,09ch,09ch,07ch,0a7h,0a6h	; a02c  ....|........|..
	defb 0a7h,0a6h,0a7h,09ch,09ch,09dh,09ch,07ch,080h,07fh,0a7h,0a6h,0a7h,09ch,07ch,080h	; a03c  .......|......|.
	defb 0a7h,0a6h,0a7h,0a6h,0d7h,07ch,0a7h,0a6h,0a7h,0a6h,0a7h,09ch,0a7h,0a6h,0a7h,0a6h	; a04c  .....|..........
	defb 0a7h,0a6h,0f5h,0f6h,0f6h,0f7h,0f7h,0f8h,0f9h,09fh,03dh,03eh,05ah,05bh,0fbh,0fch	; a05c  ..........=>Z[..
	defb 09fh,03dh,03eh,05bh,0fbh,0fdh,0a6h,09fh,03dh,05bh,0fbh,0fdh,0a6h,0c1h,076h,0aeh	; a06c  .=>[....=[....v.
	defb 0eah,0fdh,0a6h,09fh,075h,0aeh,0fah,0fdh,0a6h,0a7h,09fh,0aeh,0fah,0fdh,0a6h,0a7h	; a07c  ....u...........
	defb 0a6h,0aeh,0fah,02dh,0a6h,0a7h,0a6h,0aeh,0a6h,0a7h,0a6h,0a7h,0a6h,0aeh,0a6h,0a7h	; a08c  ...-............
	defb 0a6h,0a7h,0a6h,0aeh,0adh,0adh,0adh,0adh,0adh,0aeh,084h,084h,084h,084h,084h,084h	; a09c  ................
	defb 0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0afh,0afh,0afh,0afh	; a0ac  ................
	defb 0afh,0afh,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h,0a7h,084h,0a7h,084h,0a7h,0a6h,084h	; a0bc  ................
	defb 03dh,084h,03dh,084h,0a7h,0a6h,0a7h,0a6h,0a7h,0a4h,08ah,0a6h,0a7h,0a6h,0a4h,070h	; a0cc  =.=............p
	defb 08ah,0a6h,0a7h,0a4h,070h,080h,08ah,0a6h,0a7h,09ch,07ah,07fh,08ah,0a6h,0a7h,0a6h	; a0dc  ....p.....z.....
	defb 09ch,07ch,0a7h,0a6h,0a7h,0a6h,0a7h,09ch,080h,07fh,080h,07fh,080h,07fh,07fh,080h	; a0ec  .|..............
	defb 07fh,080h,07fh,080h,07ch,085h,080h,07fh,080h,07fh,07dh,07eh,07ch,080h,07fh,080h	; a0fc  ....|.....}~|...
	defb 07eh,07dh,07eh,07ah,080h,07fh,07dh,07eh,07dh,081h,07fh,080h,07dh,07eh,083h,07fh	; a10c  ~}~z..}~}...}~..
	defb 080h,07fh,07eh,07dh,081h,080h,07fh,080h,07dh,07eh,07dh,07ch,080h,07fh,07eh,07dh	; a11c  ..~}....}~}|..~}
	defb 07eh,083h,07fh,080h,07dh,07eh,081h,07fh,080h,07fh,07eh,07dh,07ch,080h,07fh,080h	; a12c  ~...}~....~}|...
	defb 07fh,080h,07fh,080h,07fh,080h,080h,07fh,080h,07fh,080h,07fh,07fh,080h,07fh,080h	; a13c  ................
	defb 07fh,080h,080h,07fh,080h,07fh,080h,07fh,07fh,080h,07fh,080h,07fh,080h,080h,07fh	; a14c  ................
	defb 080h,07fh,080h,07fh,075h,065h,05bh,05bh,05bh,065h,075h,06dh,065h,065h,065h,06dh	; a15c  ....ue[[[eumeeem
	defb 06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh	; a16c  mmmmmmmmmmmmmmmm
	defb 06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh	; a17c  mmmmmmmmmmmmmmmm
	defb 06dh,06dh,06dh,06dh,0a2h,0a2h,0a2h,0a2h,09fh,0a2h,0a7h,0a6h,0a7h,0a6h,0a7h,0a6h	; a18c  mmmm............
	defb 098h,0a6h,0a7h,0a6h,0a7h,0a4h,078h,098h,0a4h,099h,0a5h,078h,080h,07fh,080h,07fh	; a19c  ......x....x....
	defb 080h,062h,07fh,080h,07fh,080h,07fh,062h,080h,07fh,080h,07fh,062h,07dh,07fh,080h	; a1ac  .b.....b....b}..
	defb 07fh,080h,062h,07eh,080h,07fh,080h,07fh,080h,088h,07fh,080h,07fh,080h,07fh,062h	; a1bc  ..b~...........b
	defb 07fh,080h,07fh,080h,07fh,080h,080h,07fh,080h,07fh,080h,07fh,07ah,080h,07fh,080h	; a1cc  ............z...
	defb 07fh,080h,07dh,07ah,085h,085h,085h,085h,07eh,07dh,07eh,07dh,07eh,07dh,07dh,07eh	; a1dc  ..}z....~}~}~}}~
	defb 07dh,07eh,07dh,07eh,062h,064h,064h,07dh,07eh,07dh,07fh,080h,07fh,062h,064h,064h	; a1ec  }~}~bdd}~}...bdd
	defb 080h,07fh,080h,07fh,080h,07fh,07fh,080h,07fh,080h,07fh,080h,080h,07fh,080h,07fh	; a1fc  ................
	defb 080h,07fh,07fh,080h,07fh,080h,07fh,080h,0abh,03dh,03dh,046h,03dh,05bh,0abh,03dh	; a20c  .........==F=[.=
	defb 03eh,03dh,046h,03dh,0ach,0afh,0afh,0afh,0afh,0afh,03dh,046h,03dh,03eh,03dh,05bh	; a21c  >=F=......=F=>=[
	defb 03eh,03dh,046h,03dh,03eh,03dh,03dh,046h,03dh,05bh,03dh,05bh,03eh,03dh,03eh,03dh	; a22c  >=F=>==F=[=[>=>=
	defb 046h,03dh,03dh,03eh,03dh,046h,03dh,05bh,0afh,0afh,0afh,0afh,0afh,0afh,03eh,03dh	; a23c  F==>=F=[......>=
	defb 046h,03dh,05bh,03dh,03dh,03eh,03dh,046h,03dh,05bh,03eh,03dh,05bh,03dh,05bh,05bh	; a24c  F=[==>=F=[>=[=[[
	defb 0c3h,07ah,07fh,080h,07fh,080h,09ch,084h,085h,085h,085h,085h,0afh,0afh,0afh,0afh	; a25c  .z..............
	defb 0afh,0afh,0a7h,0d7h,0c3h,0c3h,0c3h,078h,0a7h,0a6h,0d7h,09ch,09ch,07ch,0a7h,0a6h	; a26c  .......x.....|..
	defb 0a7h,0a6h,0a7h,09ch,07fh,080h,085h,085h,085h,085h,085h,085h,09dh,09dh,09ch,081h	; a27c  ................
	defb 0afh,0afh,0bch,0bdh,0c2h,081h,078h,098h,0bfh,0beh,0c2h,081h,07dh,0a1h,0fah,0c0h	; a28c  ......x.....}...
	defb 0c2h,081h,07eh,07dh,099h,099h,0a5h,088h,0a7h,0a6h,0a7h,0a6h,0a7h,0a4h,0a7h,0a6h	; a29c  ..~}............
	defb 0a7h,0a6h,0a4h,078h,0a7h,0a6h,0a7h,0a4h,079h,07dh,0a7h,0a6h,0a7h,09ch,079h,07eh	; a2ac  ...x....y}....y~
	defb 0a7h,0a6h,0a7h,0a6h,0a7h,09ch,0a7h,0a6h,0a7h,0a6h,0a7h,0a4h,07eh,07dh,052h,051h	; a2bc  ............~}RQ
	defb 03ah,03ah,0c3h,053h,0d4h,03dh,0d4h,0d4h,054h,0d4h,03dh,03dh,0d4h,0d4h,055h,0a8h	; a2cc  ::.S.=..T.==..U.
	defb 0a8h,0a8h,0a8h,0a8h,055h,0aah,0aah,0aah,0aah,0aah,055h,0d5h,0abh,0d0h,047h,056h	; a2dc  ....U.....U...GV
	defb 055h,0bfh,0beh,0c2h,042h,055h,055h,0fah,0c0h,0c2h,043h,055h,0c3h,056h,0d4h,047h	; a2ec  U...BUU...CU.V.G
	defb 078h,053h,07eh,0c3h,0c3h,051h,053h,0d4h,052h,053h,0d4h,0d4h,0ach,0afh,055h,0d4h	; a2fc  xS~..QS.RS....U.
	defb 0d4h,0d3h,0abh,0d0h,055h,0bah,0c2h,0fah,0abh,0afh,054h,0bah,0b9h,0b0h,0b1h,0b2h	; a30c  ....U.....T.....
	defb 055h,0fah,0b0h,059h,0b3h,0b4h,054h,059h,059h,059h,059h,059h,055h,0b1h,0b2h,059h	; a31c  U..Y..TYYYYYU..Y
	defb 0b1h,0b2h,055h,0b3h,0b4h,059h,0b3h,0b4h,058h,059h,059h,059h,059h,059h,05fh,059h	; a32c  ..U..Y..XYYYYY_Y
	defb 059h,059h,059h,059h,055h,0d5h,03dh,03dh,0d0h,0d5h,078h,05fh,0d5h,0d5h,03dh,03dh	; a33c  YYYYU.==..x_..==
	defb 07dh,0c3h,060h,0d4h,0d5h,0d5h,07eh,0c3h,078h,060h,04dh,04dh,0c3h,02fh,02eh,071h	; a34c  }.`...~.x`MM./.q
	defb 02fh,02eh,030h,0a8h,0a8h,0a8h,0a8h,0a8h,031h,0aah,0aah,0aah,0aah,0aah,030h,06dh	; a35c  /.0.....1.....0m
	defb 06dh,06dh,06dh,06dh,031h,06dh,06dh,06dh,06dh,06dh,031h,06dh,06dh,06dh,06dh,06dh	; a36c  mmmm1mmmmm1mmmmm
	defb 02fh,02eh,071h,02fh,02eh,071h,0a8h,0a8h,0a8h,0a8h,0a8h,0a8h,0aah,0aah,0aah,0aah	; a37c  /.q/.q..........
	defb 0aah,0aah,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh,06dh	; a38c  ..mmmmmmmmmmmmmm
	defb 06dh,06dh,06dh,06dh,02fh,02eh,071h,02fh,079h,0c3h,0a8h,0a8h,0a8h,0a8h,06eh,0c3h	; a39c  mmmm/.q/y.....n.
	defb 0aah,0aah,0aah,0d6h,06ch,079h,06dh,06dh,06dh,0aeh,06ch,0c3h,06dh,06dh,06dh,0aeh	; a3ac  ....lymmm.l.mmm.
	defb 06ch,079h,06dh,06dh,06dh,0aeh,059h,06eh,08dh,06dh,06dh,06dh,06dh,06dh,030h,06dh	; a3bc  lymmm.Yn.mmmmm0m
	defb 06dh,06dh,06dh,06dh,031h,06dh,06dh,06dh,06dh,06dh,078h,08dh,06dh,06dh,06dh,06dh	; a3cc  mmmm1mmmmmx.mmmm
	defb 0c3h,030h,06dh,06dh,06dh,06dh,078h,031h,033h,067h,032h,033h,06dh,074h,0ach,0bbh	; a3dc  .0mmmmx13g23mt..
	defb 0bbh,0bbh,06dh,074h,0abh,072h,072h,072h,074h,0bch,0bdh,0c2h,075h,06dh,074h,0bfh	; a3ec  ..mt.rrrt...umt.
	defb 0beh,0c2h,075h,06dh,074h,0b7h,0c0h,0c2h,075h,06dh,067h,032h,033h,067h,032h,033h	; a3fc  ..umt...umg23g23
	defb 0b1h,0b2h,059h,0b1h,0b2h,06ch,0b3h,0b4h,059h,0b3h,0b4h,06ch,0b1h,0b2h,0bfh,0c0h	; a40c  ..Y..l..Y..l....
	defb 0c0h,06ch,0b3h,0b4h,059h,067h,033h,067h,06dh,06dh,067h,079h,07dh,07eh,067h,033h	; a41c  .l..Yg3gmmgy}~g3
	defb 079h,07dh,064h,070h,062h,064h,085h,064h,085h,064h,0a8h,0a8h,0a8h,0a8h,0a8h,0a8h	; a42c  y}dpbd.d.d......
	defb 0aah,0aah,0aah,0aah,0aah,0aah,078h,0c3h,078h,0c3h,078h,0c3h,07fh,088h,064h,06fh	; a43c  ......x.x.x...do
	defb 070h,064h,080h,07fh,080h,07fh,080h,07fh,064h,085h,064h,085h,064h,085h,0a8h,0a8h	; a44c  pd......d.d.d...
	defb 0a8h,0a8h,0a8h,0a8h,0aah,0aah,0aah,0aah,0aah,0aah,078h,0c3h,0c3h,078h,078h,0c3h	; a45c  ..........x..xx.
	defb 06fh,070h,064h,088h,089h,064h,080h,07fh,080h,07fh,080h,07fh,085h,064h,085h,085h	; a46c  opd..d.......d..
	defb 064h,085h,0a8h,0a8h,0a8h,0a8h,0a8h,0a8h,0aah,0aah,0aah,0aah,0d6h,0aah,078h,0c3h	; a47c  d.............x.
	defb 078h,082h,0abh,079h,06fh,070h,064h,0b1h,0b2h,079h,080h,07fh,088h,0b3h,0b4h,079h	; a48c  x..yopd..y.....y

; ----------------------------------------------------------------------
; DATOS mapa: 18 filas de 9 bloques
;   0xa49c..0xa53e  (162 bytes)
DATA_mapa:
	defb 024h,024h,018h,01ch,022h,024h,024h,024h,024h,005h,024h,016h,019h,01dh,01ch,024h	; a49c  $$.."$$$$.$....$
	defb 024h,024h,024h,027h,017h,01ah,01eh,020h,01dh,01ch,024h,024h,024h,016h,01bh,01fh	; a4ac  $$$'... ..$$$...
	defb 000h,000h,021h,024h,005h,024h,00ah,006h,000h,000h,000h,021h,024h,024h,027h,00bh	; a4bc  ..!$.$.....!$$'.
	defb 007h,000h,012h,000h,015h,023h,024h,024h,00ch,008h,00fh,011h,025h,014h,023h,005h	; a4cc  .....#$$....%.#.
	defb 024h,00dh,009h,00eh,010h,026h,013h,023h,024h,024h,024h,029h,024h,024h,029h,024h	; a4dc  $....&.#$$$)$$)$
	defb 023h,024h,024h,005h,024h,024h,024h,005h,024h,024h,024h,024h,027h,039h,03ah,03bh	; a4ec  #$$.$$$.$$$$'9:;
	defb 023h,005h,024h,005h,027h,022h,024h,024h,024h,024h,024h,024h,027h,02fh,001h,023h	; a4fc  #.$.'"$$$$$$'/.#
	defb 024h,024h,024h,005h,024h,027h,030h,002h,023h,005h,024h,024h,024h,024h,027h,031h	; a50c  $$$.$'0.#.$$$$'1
	defb 003h,023h,027h,022h,024h,022h,023h,027h,032h,004h,023h,027h,033h,034h,035h,023h	; a51c  .#'"$"#'2.#'345#
	defb 027h,029h,029h,023h,027h,036h,037h,038h,023h,005h,024h,024h,024h,029h,029h,029h	; a52c  '))#'678#.$$$)))
	defb 029h,023h	; a53c

; ----------------------------------------------------------------------
; DATOS dibujos_del_terreno: 256 caracteres de ocho bytes
;   0xa53e..0xad3e  (2048 bytes)
DATA_dibujos_del_terreno:
	defb 03eh,041h,041h,041h,041h,07fh,041h,041h,03eh,041h,041h,040h,040h,041h,041h,03eh	; a53e  >AAAA.AA>AA@@AA>
	defb 07eh,041h,041h,041h,041h,041h,041h,07eh,07fh,040h,040h,07eh,040h,040h,040h,07fh	; a54e  ~AAAAAA~.@@~@@@.
	defb 07fh,040h,040h,07eh,040h,040h,040h,040h,03eh,041h,040h,040h,04fh,041h,041h,03eh	; a55e  .@@~@@@@>A@@OAA>
	defb 041h,041h,041h,07fh,041h,041h,041h,041h,01ch,008h,008h,008h,008h,008h,008h,01ch	; a56e  AAA.AAAA........
	defb 042h,044h,048h,050h,068h,044h,042h,041h,040h,040h,040h,040h,040h,040h,040h,07fh	; a57e  BDHPhDBA@@@@@@@.
	defb 041h,063h,055h,049h,041h,041h,041h,041h,041h,061h,051h,049h,045h,043h,041h,041h	; a58e  AcUIAAAAAaQIECAA
	defb 03eh,041h,041h,041h,041h,041h,041h,03eh,07eh,041h,041h,041h,041h,07eh,040h,040h	; a59e  >AAAAAA>~AAAA~@@
	defb 07eh,041h,041h,041h,041h,07eh,042h,041h,03eh,041h,040h,03eh,001h,001h,041h,03eh	; a5ae  ~AAAA~BA>A@>..A>
	defb 07fh,008h,008h,008h,008h,008h,008h,008h,041h,041h,041h,041h,041h,041h,041h,03eh	; a5be  ........AAAAAAA>
	defb 041h,041h,022h,022h,014h,014h,008h,008h,041h,022h,014h,008h,008h,008h,008h,008h	; a5ce  AA""....A"......
	defb 07eh,041h,041h,07eh,041h,041h,041h,07eh,000h,000h,00eh,011h,020h,020h,010h,010h	; a5de  ~AA~AAA~....  ..
	defb 020h,040h,080h,040h,080h,080h,040h,040h,060h,010h,020h,040h,020h,010h,00eh,001h	; a5ee   @.@..@@`. @ ...
	defb 00fh,030h,040h,040h,040h,020h,040h,080h,080h,080h,080h,040h,030h,008h,030h,040h	; a5fe  .0@@@ @....@0.0@
	defb 080h,080h,080h,080h,080h,060h,011h,00eh,000h,000h,000h,000h,000h,001h,08eh,070h	; a60e  .....`.........p
	defb 004h,004h,004h,018h,020h,040h,080h,000h,080h,040h,040h,020h,010h,010h,010h,008h	; a61e  .... @...@@ ....
	defb 001h,001h,002h,001h,001h,001h,002h,001h,0e0h,040h,020h,010h,020h,040h,040h,080h	; a62e  .........@ . @@.
	defb 0f0h,008h,004h,002h,002h,001h,001h,001h,000h,000h,000h,000h,000h,080h,0e8h,017h	; a63e  ................
	defb 000h,000h,000h,0c0h,038h,005h,003h,001h,000h,003h,00ch,010h,020h,020h,022h,025h	; a64e  ....8.......  "%
	defb 019h,002h,01ch,020h,020h,020h,020h,020h,020h,020h,020h,020h,010h,010h,008h,007h	; a65e  ...         ....
	defb 004h,00ch,010h,02ch,014h,004h,008h,0f0h,002h,003h,002h,00ch,010h,018h,004h,004h	; a66e  ...,............
	defb 000h,0f8h,004h,002h,002h,001h,003h,002h,000h,000h,000h,001h,006h,018h,010h,010h	; a67e  ................
	defb 010h,010h,010h,012h,00dh,000h,000h,000h,001h,001h,001h,0aah,054h,000h,000h,000h	; a68e  ............T...
	defb 000h,000h,000h,0fch,002h,001h,001h,001h,001h,005h,009h,01ah,03fh,07fh,0eeh,0e1h	; a69e  ............?...
	defb 0ffh,0ffh,026h,07fh,0ebh,055h,0aah,0ffh,0fdh,0fah,0f5h,0fah,001h,007h,01fh,07fh	; a6ae  ..&..U..........
	defb 001h,003h,007h,007h,003h,007h,00fh,007h,003h,003h,001h,007h,00fh,007h,007h,003h	; a6be  ................
	defb 0eah,035h,00fh,007h,003h,0dbh,081h,000h,055h,0aah,0fdh,077h,02eh,004h,021h,0f7h	; a6ce  .5......U..w..!.
	defb 0ffh,003h,007h,00fh,00fh,00fh,007h,003h,0fah,0f5h,0cbh,0d7h,0afh,09fh,03fh,07fh	; a6de  ..............?.
	defb 07ch,0feh,028h,0b7h,0e7h,0feh,0feh,0fch,0d5h,0eah,080h,0c0h,0c0h,0c0h,080h,0eah	; a6ee  |.(.............
	defb 010h,000h,001h,0feh,07ch,043h,08fh,0e0h,04fh,068h,094h,093h,03eh,06ah,0fdh,0efh	; a6fe  ....|C..Oh..>j..
	defb 0ffh,0ffh,0aah,07eh,081h,048h,042h,0dbh,0ffh,094h,0c8h,07fh,03fh,00fh,003h,0a8h	; a70e  ...~.HB.....?...
	defb 0a0h,080h,0c0h,0e0h,0e0h,0f0h,0f0h,0f8h,03ch,06eh,020h,0efh,0f4h,080h,0c1h,0e3h	; a71e  ........<n .....
	defb 0dfh,0efh,0e7h,0f9h,0e0h,0c4h,088h,011h,007h,003h,003h,0feh,0feh,0feh,0ebh,055h	; a72e  ...............U
	defb 012h,048h,022h,044h,001h,001h,003h,003h,001h,003h,007h,007h,0fch,003h,007h,00fh	; a73e  .H"D............
	defb 0f0h,0f0h,0e0h,0e0h,0c0h,01fh,00fh,00fh,0f0h,00fh,0e0h,00fh,01fh,01fh,03fh,07fh	; a74e  ..............?.
	defb 000h,001h,0fch,0f0h,05fh,0b7h,05fh,048h,003h,0fch,0feh,0d7h,0bbh,0d7h,0bbh,07dh	; a75e  ...._._H.......}
	defb 0dbh,0a1h,0c0h,0c1h,0c0h,0d5h,082h,095h,044h,088h,044h,000h,003h,00fh,01fh,03fh	; a76e  ........D.D....?
	defb 0fch,0f8h,0c0h,0c0h,080h,003h,007h,00fh,0b5h,014h,0ddh,0bbh,06eh,07eh,03ch,010h	; a77e  ............n~<.
	defb 0dfh,00fh,0e0h,03fh,0c0h,07fh,07fh,07eh,0feh,0f8h,00fh,0e0h,0c0h,012h,024h,012h	; a78e  ...?...~......$.
	defb 0f0h,0e0h,03fh,0a0h,050h,0a0h,040h,0a0h,0ffh,0ffh,0b9h,010h,0aah,055h,054h,0d7h	; a79e  ..?.P.@......UT.
	defb 07fh,07fh,07fh,03ah,01ch,00ch,000h,000h,05fh,0bfh,0fdh,004h,000h,018h,020h,000h	; a7ae  ...:...._..... .
	defb 0fbh,0e0h,098h,0ech,074h,0a6h,0d2h,062h,0f5h,0fah,0f5h,005h,003h,0f0h,03fh,0ffh	; a7be  ....t..b......?.
	defb 0bah,02ah,015h,02ah,014h,0f3h,01eh,03fh,0feh,0f8h,0f0h,0e0h,03fh,0c0h,080h,009h	; a7ce  .*.*...?....?...
	defb 0feh,0fch,0fch,0f8h,0f8h,0fch,0f8h,0f0h,0f8h,0f0h,0f8h,0fch,0f8h,0f0h,0f0h,0f8h	; a7de  ................
	defb 000h,010h,0bch,000h,024h,0ffh,0c0h,03fh,0e0h,0ech,0ffh,0ffh,0ech,0e0h,0c0h,0c0h	; a7ee  ....$..?........
	defb 0f0h,01fh,01fh,03fh,07fh,03fh,01fh,03fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a7fe  ...?.?.?........
	defb 0aeh,057h,044h,090h,050h,000h,0feh,0fch,011h,03fh,0ffh,0cfh,01ch,0ffh,07fh,03eh	; a80e  .WD.P....?.....>
	defb 0ffh,0feh,0fch,0f8h,0e0h,000h,000h,0fdh,014h,0ffh,0ffh,0c7h,0c1h,080h,000h,000h	; a81e  ................
	defb 055h,0aah,055h,0ffh,0ffh,0ffh,07fh,01eh,03fh,080h,000h,080h,0ffh,080h,0c0h,0e0h	; a82e  U.U.....?.......
	defb 000h,0c0h,01fh,00fh,007h,002h,0d5h,045h,03ch,07eh,0ffh,0ffh,0ffh,0ffh,07eh,03ch	; a83e  .......E<~....~<
	defb 0f8h,00bh,00dh,0e4h,0f2h,0f4h,0f8h,00bh,000h,018h,03ch,07eh,07eh,03ch,018h,000h	; a84e  ..........<~~<..
	defb 000h,004h,022h,014h,05dh,0d7h,0efh,000h,0feh,001h,081h,0c3h,042h,0a1h,055h,0aah	; a85e  ..".].......B.U.
	defb 0bch,0f6h,004h,080h,0c0h,080h,0feh,0ach,057h,0ach,0f0h,0c0h,050h,057h,040h,05bh	; a86e  ........W...PW@[
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah,000h,000h,000h,0ffh,000h,07dh,055h,055h	; a87e  U.U.U.U......}UU
	defb 018h,000h,000h,000h,001h,082h,0bah,0aah,0aah,055h,0aah,055h,0aah,055h,0aah,055h	; a88e  .........U.U.U.U
	defb 0feh,0feh,0fch,0f8h,0fch,0feh,0feh,0ffh,055h,0aah,055h,0aah,055h,0aah,055h,0aah	; a89e  ........U.U.U.U.
	defb 0c0h,03fh,0e0h,03fh,0e0h,01fh,0f0h,007h,0ffh,0ffh,0ffh,014h,03eh,07fh,07fh,0ffh	; a8ae  .?.?........>...
	defb 0ffh,0ffh,007h,01fh,07fh,0ffh,0ffh,0ffh,0ffh,09dh,0cbh,080h,0e0h,0f0h,0ach,0ffh	; a8be  ................
	defb 0ffh,0bfh,05dh,0aah,055h,0aah,055h,0aah,0ffh,0bfh,05dh,0abh,057h,0abh,055h,0abh	; a8ce  ..].U.U...].W.U.
	defb 055h,0abh,057h,0afh,057h,0afh,057h,054h,055h,0aah,0d5h,0eah,0f5h,0eah,0d5h,0aah	; a8de  U.W.W.WTU.......
	defb 0ffh,0aeh,0dch,0f8h,0d0h,0b8h,0dch,0feh,0aah,0abh,057h,0afh,057h,0bbh,0fdh,0ffh	; a8ee  ..........W.W...
	defb 022h,0eeh,0f5h,005h,0bdh,0feh,010h,020h,0bfh,07eh,0ffh,0beh,05fh,0beh,07fh,0feh	; a8fe  "...... .~.._...
	defb 0ffh,0ffh,0ffh,0ffh,0e0h,0e0h,0f8h,0f8h,087h,017h,02bh,04fh,05fh,017h,02fh,003h	; a90e  ..........+O_./.
	defb 0ffh,0ffh,0ffh,07fh,03fh,03fh,017h,007h,000h,0dfh,000h,000h,000h,000h,0efh,000h	; a91e  ....??..........
	defb 000h,0fbh,000h,000h,000h,000h,0f7h,000h,0fdh,0fbh,0ffh,0ffh,0ffh,0ffh,0f7h,0ffh	; a92e  ................
	defb 0ffh,0dfh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,01fh,02bh,00fh,00fh,007h,007h,017h,007h	; a93e  .........+......
	defb 0edh,0dbh,0e4h,0d2h,089h,0cch,0cah,0e4h,0ffh,0ffh,0a8h,0f0h,0e0h,0e0h,0a0h,0ffh	; a94e  ................
	defb 0b3h,0c6h,0fdh,03ch,07eh,07eh,000h,000h,0ffh,0ffh,0ffh,0ffh,03fh,00eh,05fh,0aah	; a95e  ...<~~......?._.
	defb 034h,066h,07fh,07fh,07fh,03fh,01fh,00fh,0dch,05eh,051h,029h,0fch,0f8h,0f0h,0e0h	; a96e  4f...?...^Q)....
	defb 0fah,0ffh,0d5h,0eah,0f5h,0f4h,0f7h,0ffh,015h,04bh,0dfh,0efh,0ffh,057h,08fh,0ffh	; a97e  .........K...W..
	defb 098h,0c0h,01fh,00fh,00fh,01fh,01fh,0c0h,007h,0d4h,013h,0beh,007h,02fh,017h,00bh	; a98e  ............./..
	defb 055h,0aah,055h,0aah,055h,0aah,051h,0a0h,0c0h,01fh,0e0h,00fh,0f8h,00fh,0fch,0feh	; a99e  U.U.U.Q.........
	defb 055h,0aah,0aah,055h,0aah,0aah,0aah,055h,055h,0aah,055h,055h,0aah,0aah,055h,0aah	; a9ae  U..U...UU.UU..U.
	defb 0aah,055h,0aah,055h,0aah,055h,055h,0aah,0d4h,006h,0c1h,07fh,004h,0f7h,004h,075h	; a9be  .U.U.UU........u
	defb 000h,000h,080h,000h,080h,040h,0a2h,055h,014h,00ah,015h,02ah,055h,0aah,055h,0aah	; a9ce  .....@.U...*U.U.
	defb 005h,00ah,015h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,0aah,055h	; a9de  ....U.U.U.U.U..U
	defb 05ah,042h,081h,000h,000h,080h,040h,0a1h,0e5h,0f5h,07fh,03fh,01fh,01fh,00fh,003h	; a9ee  ZB....@....?....
	defb 00fh,007h,003h,007h,00fh,007h,003h,003h,0ffh,07fh,033h,0cch,0b7h,06ah,09dh,07bh	; a9fe  ..........3..j.{
	defb 007h,0f9h,0f0h,003h,0fch,00fh,00fh,00fh,003h,003h,00fh,01fh,0f8h,07bh,067h,09eh	; aa0e  .............{g.
	defb 03eh,01ch,05fh,0e0h,01fh,0dfh,02eh,0e1h,0f8h,0c0h,00dh,007h,0f8h,0fbh,0e7h,09fh	; aa1e  >._.............
	defb 0ffh,03fh,00fh,007h,0f5h,0aah,055h,0aah,0e0h,0f0h,007h,003h,084h,084h,098h,060h	; aa2e  .?....U........`
	defb 0e5h,0f5h,07fh,03fh,01fh,01fh,01fh,01fh,007h,007h,003h,001h,0f5h,0eah,0f5h,0eah	; aa3e  ...?............
	defb 055h,0aah,05dh,0beh,01ch,03eh,018h,09eh,03fh,07fh,0f1h,0e6h,01fh,0dfh,02eh,0e1h	; aa4e  U.]..>..?.......
	defb 067h,077h,0ffh,0feh,0fch,0f0h,080h,07fh,0fch,0f0h,00ah,055h,0abh,0dfh,003h,00fh	; aa5e  gw.........U....
	defb 065h,075h,0fbh,0fbh,078h,07bh,067h,09fh,0fbh,0fah,0f1h,0e6h,01fh,0dfh,02eh,0e1h	; aa6e  eu..x{g.........
	defb 055h,0aah,0bbh,0ffh,0ffh,0ffh,0ffh,07eh,00dh,09ch,03ch,0ffh,0ffh,0ffh,0ffh,081h	; aa7e  U......~..<.....
	defb 081h,0ffh,0ffh,0ffh,0ffh,0ddh,0aah,055h,00fh,087h,00fh,087h,00fh,087h,00fh,087h	; aa8e  .......U........
	defb 0f5h,0fah,03fh,09fh,00fh,08fh,00fh,08fh,044h,0aah,055h,0ffh,0ffh,0ffh,0ffh,0ffh	; aa9e  ..?.....D.U.....
	defb 0feh,0fdh,0feh,0fdh,0feh,0fdh,0feh,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,055h,0aah	; aaae  ..............U.
	defb 001h,001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,0fch,0f3h,0efh,0dfh,0dfh,0bfh,087h	; aabe  ......?.........
	defb 0ffh,03fh,0cfh,0f7h,0fbh,0fbh,0fdh,01dh,0b8h,0bfh,0deh,0deh,0efh,0f3h,0fch,0ffh	; aace  .?..............
	defb 061h,07dh,0fbh,0fbh,077h,04fh,03fh,0ffh,001h,001h,001h,001h,001h,001h,001h,001h	; aade  a}..wO?.........
	defb 080h,080h,001h,001h,001h,001h,001h,001h,0ffh,0c3h,081h,081h,081h,081h,0c3h,0ffh	; aaee  ................
	defb 0afh,0bch,0c1h,0c3h,0c7h,0dbh,0bdh,0beh,087h,07ch,078h,070h,048h,084h,082h,081h	; aafe  .........|xpH...
	defb 05fh,0afh,05fh,02fh,05fh,0afh,05fh,03fh,0aah,055h,0ffh,0ffh,0ffh,077h,0aah,055h	; ab0e  _._/_._?.U...w.U
	defb 0ffh,0ffh,0ceh,0b5h,0beh,0a7h,0b5h,0ceh,0ffh,0feh,07ch,0b8h,0f8h,078h,0b0h,070h	; ab1e  ..........|..x.p
	defb 0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0e0h,0c0h,080h,000h	; ab2e  ................
	defb 081h,042h,024h,018h,059h,0bfh,07eh,0ffh,0f8h,0f8h,0f0h,0e0h,0f5h,06ah,0aah,055h	; ab3e  .B$.Y.~......j.U
	defb 081h,043h,027h,01fh,01fh,037h,04fh,087h,0ffh,0eeh,0f5h,0fah,0ffh,0edh,0f6h,0ffh	; ab4e  .C'..7O.........
	defb 007h,01fh,03fh,07fh,0f5h,0eah,0f5h,0fbh,02ah,055h,028h,003h,007h,01fh,03fh,07fh	; ab5e  ..?.....*U(...?.
	defb 0ffh,0fbh,0f5h,0ebh,07fh,03fh,01fh,007h,0ffh,0ffh,03fh,01fh,01fh,03fh,07fh,0ffh	; ab6e  .....?....?..?..
	defb 0feh,05eh,0bch,0fch,0f8h,0f0h,0e0h,0c0h,000h,0feh,0fch,0f8h,0f0h,0f0h,0f8h,0fch	; ab7e  .^..............
	defb 0f8h,0fch,0feh,09fh,09fh,0f3h,0f3h,0ffh,002h,0fah,0fdh,0c0h,0f0h,0f8h,0fch,003h	; ab8e  ................
	defb 00ah,00fh,00fh,00fh,00fh,00fh,00fh,00ah,083h,0c7h,0ffh,0afh,0d7h,0afh,0dfh,0ffh	; ab9e  ................
	defb 0ffh,0c7h,081h,0e0h,0c0h,080h,0ffh,001h,0ffh,0d5h,0efh,0f3h,0e1h,0c1h,0c1h,0e3h	; abae  ................
	defb 0ffh,0ddh,0e8h,080h,0c0h,0e4h,0e2h,0e0h,0c0h,084h,0c8h,0e0h,0c0h,088h,0c4h,0c0h	; abbe  ................
	defb 080h,0c2h,0e4h,080h,0c0h,0e2h,0f7h,0ffh,0ffh,042h,024h,0ffh,0ffh,022h,077h,0ffh	; abce  .........B$.."w.
	defb 000h,042h,024h,000h,000h,024h,042h,000h,0ffh,0f7h,062h,0ffh,0ffh,024h,042h,0ffh	; abde  .B$..$B...b..$B.
	defb 081h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0c0h,0e0h,0e0h,0f0h,0f8h,0fch,0d7h,0d3h	; abee  ................
	defb 0e0h,0c0h,0c0h,080h,0c0h,0c0h,0e0h,0f0h,07fh,03fh,01fh,01fh,00fh,00fh,00fh,01fh	; abfe  .........?......
	defb 080h,000h,0fdh,010h,001h,004h,020h,009h,070h,0cch,08dh,0d9h,022h,0e4h,04bh,053h	; ac0e  ...... .p...".KS
	defb 0d2h,0b8h,006h,0e0h,01bh,0feh,0c3h,01ah,00eh,0d0h,0e7h,000h,000h,0ffh,0ffh,0ffh	; ac1e  ................
	defb 00eh,0d0h,0e7h,0fbh,003h,012h,0bbh,0f6h,037h,033h,0bdh,06fh,052h,0a8h,04dh,0afh	; ac2e  ........73.oR.M.
	defb 08eh,020h,004h,010h,003h,048h,0edh,024h,000h,0dfh,00ah,014h,009h,014h,0d7h,00dh	; ac3e  . ...H.$........
	defb 0b6h,05ch,02ch,052h,052h,0dbh,0e9h,093h,0fch,0f8h,0e0h,080h,080h,080h,000h,000h	; ac4e  .\,RR...........
	defb 03fh,007h,0fch,001h,0feh,000h,000h,0ffh,0d5h,0fbh,0aeh,073h,0ffh,0ddh,07ah,002h	; ac5e  ?..........s..z.
	defb 0ffh,002h,0fbh,002h,006h,00eh,01ch,001h,07fh,080h,0c0h,0e0h,0e0h,0f1h,0fdh,0f4h	; ac6e  ................
	defb 088h,00fh,018h,0dch,00ch,00eh,055h,013h,000h,000h,000h,000h,0feh,0feh,002h,0fdh	; ac7e  ......U.........
	defb 02ch,010h,060h,080h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,01ah,0a8h,03ah,050h	; ac8e  ,.`...........:P
	defb 0a0h,0e7h,008h,0afh,010h,09fh,040h,0ffh,0ffh,0e0h,007h,09eh,058h,090h,0a8h,080h	; ac9e  ......@.....X...
	defb 0feh,0ffh,0fch,0feh,0fbh,0feh,0fch,0f8h,0b5h,04eh,012h,0bbh,0d9h,0ach,027h,070h	; acae  .........N....'p
	defb 0d0h,0e0h,0c0h,0c0h,080h,0c0h,0a0h,051h,0fch,0fch,0feh,0fbh,0f8h,084h,098h,060h	; acbe  .......Q.......`
	defb 0e0h,0e0h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0f0h,0c0h,0e0h,0f0h,0c0h,0e0h,0c0h,0f0h	; acce  ................
	defb 09ah,075h,0fbh,0feh,0f8h,0f0h,0e0h,0f0h,0fbh,0fah,0f1h,0e6h,01fh,020h,0fch,0e0h	; acde  .u........... ..
	defb 065h,08ah,0ffh,0fbh,0f8h,0c0h,0ffh,0ffh,004h,0f0h,01fh,007h,003h,0ffh,0ffh,0ffh	; acee  e...............
	defb 0e5h,0f5h,0fbh,0fbh,01fh,007h,0ffh,0ffh,004h,005h,031h,016h,00fh,007h,060h,0a0h	; acfe  ..........1...`.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0b0h,010h,040h,010h,050h,010h,000h,050h	; ad0e  ..........@.P..P
	defb 065h,075h,0fbh,07bh,038h,03bh,017h,00fh,00fh,00ah,009h,00eh,007h,007h,006h,005h	; ad1e  eu.{8;..........
	defb 000h,0e8h,076h,080h,060h,0f0h,02ch,0e6h,000h,000h,000h,098h,065h,000h,000h,000h	; ad2e  ..v.`.,.....e...

; ----------------------------------------------------------------------
; DATOS colores_lisos_del_terreno: De los 45 primeros: un color por caracter
;   0xad3e..0xad6b  (45 bytes)
DATA_colores_lisos_del_terreno:
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; ad3e  ................
	defb 01eh,01eh,01eh,01eh,01eh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; ad4e  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; ad5e  .............

; ----------------------------------------------------------------------
; DATOS colores_del_terreno: De los otros 211, ocho bytes cada uno
;   0xad6b..0xb403  (1688 bytes)
DATA_colores_del_terreno:
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,050h,050h,0e5h,0efh,0efh,0efh,0efh,0e0h	; ad6b  ........PP......
	defb 05fh,05fh,05fh,05fh,0e5h,0e5h,0e5h,0efh,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; ad7b  ____............
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0efh,0efh,0e5h,0e5h,0e5h,054h,054h,004h	; ad8b  .............TT.
	defb 0efh,0efh,0efh,0efh,0e5h,0e5h,045h,045h,020h,032h,032h,032h,032h,032h,032h,032h	; ad9b  ......EE 2222222
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e5h,0e5h,0feh,0efh,0efh,0e5h,0e5h,0e5h	; adab  ................
	defb 0efh,0efh,03eh,03eh,03eh,03eh,03eh,0efh,0e1h,001h,0e1h,01eh,01eh,0e1h,0e1h,01eh	; adbb  ..>>>>>.........
	defb 0e1h,01eh,01eh,0e1h,01eh,01eh,01eh,01eh,050h,050h,0f5h,0cfh,0c2h,0c2h,0c2h,02ch	; adcb  ........PP.....,
	defb 050h,0f5h,0f5h,052h,052h,052h,052h,0c2h,0f5h,025h,025h,025h,025h,025h,025h,025h	; addb  P..RRRR..%%%%%%%
	defb 03fh,03fh,0f3h,03fh,03ch,0ech,0ech,0ech,03fh,03fh,03fh,03ch,03ch,03ch,03ch,03ch	; adeb  ??.?<...???<<<<<
	defb 052h,052h,052h,025h,025h,025h,02ch,02ch,0c2h,0c2h,0c2h,0c2h,052h,052h,052h,052h	; adfb  RRR%%%,,....RRRR
	defb 052h,052h,052h,052h,025h,052h,052h,052h,025h,025h,025h,025h,025h,052h,052h,052h	; ae0b  RRRR%RRR%%%%%RRR
	defb 025h,052h,025h,052h,052h,052h,052h,052h,002h,052h,025h,025h,05fh,05fh,05fh,0f5h	; ae1b  %R%RRRRR.R%%___.
	defb 052h,025h,025h,02ch,02ch,02ch,02ch,02ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; ae2b  R%%,,,,,<<<<<<<<
	defb 0c2h,0c2h,0c2h,002h,052h,052h,052h,052h,012h,012h,012h,012h,012h,052h,052h,052h	; ae3b  ....RRRR.....RRR
	defb 05fh,0f5h,05fh,05fh,05fh,052h,052h,0f2h,02ch,062h,026h,062h,026h,062h,062h,061h	; ae4b  _.___RR.,b&b&bba
	defb 052h,052h,025h,052h,0f2h,0c2h,0c2h,0c2h,025h,025h,052h,0f5h,0f5h,0f5h,0f5h,0f5h	; ae5b  RR%R....%%R.....
	defb 020h,020h,02fh,025h,05fh,05fh,0f5h,05fh,062h,062h,062h,061h,061h,061h,001h,001h	; ae6b    /%__._bbbaaa..
	defb 016h,016h,016h,061h,001h,061h,061h,001h,02ch,062h,061h,061h,061h,061h,061h,061h	; ae7b  ...a.aa.,baaaaaa
	defb 05fh,05fh,05fh,0f5h,025h,052h,02fh,020h,05fh,0f5h,0f5h,0f5h,0f5h,052h,025h,02fh	; ae8b  ___.%R/ _....R%/
	defb 052h,052h,052h,052h,025h,052h,0f2h,0c2h,052h,052h,052h,052h,052h,052h,052h,052h	; ae9b  RRRR%R..RRRRRRRR
	defb 052h,052h,052h,052h,052h,052h,052h,052h,00ch,02ch,02ch,002h,0c2h,020h,0f2h,025h	; aeab  RRRRRRRR.,,.. .%
	defb 08eh,08eh,08eh,08eh,08eh,08eh,01eh,01eh,052h,025h,025h,025h,025h,025h,025h,025h	; aebb  ........R%%%%%%%
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0c3h,0c3h,03ch,03ch,03ch,00ch,0ceh,0ceh	; aecb  ..........<<<...
	defb 0ech,0ceh,0c0h,0cfh,0fch,0c0h,0ceh,0ceh,0c0h,0c1h,0c1h,0c1h,0c1h,001h,001h,01eh	; aedb  ................
	defb 03ch,0c0h,0c0h,0c1h,0c1h,0c1h,001h,001h,03ch,03ch,03ch,0c0h,0c0h,0c0h,0c1h,0c1h	; aeeb  <.......<<<.....
	defb 025h,052h,002h,052h,020h,052h,052h,052h,002h,0f2h,025h,025h,025h,025h,05fh,0f5h	; aefb  %R.R RRR..%%%%_.
	defb 081h,081h,081h,081h,081h,081h,081h,081h,045h,054h,054h,045h,045h,045h,045h,054h	; af0b  ........ETTEEEET
	defb 041h,041h,041h,041h,041h,041h,041h,041h,005h,045h,045h,045h,054h,045h,045h,004h	; af1b  AAAAAAAA.EEETEE.
	defb 0ceh,0ech,0ech,0ech,0feh,0feh,0feh,0feh,0efh,0efh,0feh,0ceh,0ceh,0ceh,0efh,0efh	; af2b  ................
	defb 0efh,0efh,0e5h,0e5h,0f5h,05fh,0f5h,05fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; af3b  ....._._........
	defb 001h,001h,001h,010h,001h,01eh,0e1h,01eh,0c1h,001h,001h,001h,0e1h,0e1h,01eh,0e1h	; af4b  ................
	defb 01eh,01eh,0feh,0feh,0feh,0feh,0feh,0feh,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e0h	; af5b  ................
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e5h,05eh,0e5h,05eh,0e5h,05eh,0e5h,05eh	; af6b  .........^.^.^.^
	defb 050h,050h,050h,045h,045h,045h,045h,040h,050h,050h,045h,045h,045h,040h,040h,040h	; af7b  PPPEEEE@PPEEE@@@
	defb 040h,054h,054h,0e5h,0e5h,0e5h,0efh,0e0h,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; af8b  @TT.............
	defb 0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0feh	; af9b  ................
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; afab  ................
	defb 0feh,0efh,0efh,0efh,0efh,0efh,0efh,0e0h,0f5h,05fh,05fh,0f5h,05fh,05fh,0f5h,0f5h	; afbb  .........__.__..
	defb 05fh,05fh,050h,05fh,05fh,05fh,05fh,05fh,040h,040h,040h,040h,054h,054h,054h,054h	; afcb  __P_____@@@@TTTT
	defb 05fh,05fh,05fh,05fh,05fh,05fh,05fh,05fh,040h,040h,040h,045h,045h,045h,045h,045h	; afdb  ________@@@EEEEE
	defb 005h,05fh,005h,005h,005h,005h,05fh,005h,005h,05fh,005h,005h,005h,005h,05fh,005h	; afeb  ._...._.._...._.
	defb 045h,047h,040h,040h,040h,040h,047h,040h,040h,047h,040h,040h,040h,040h,047h,040h	; affb  EG@@@@G@@G@@@@G@
	defb 045h,045h,045h,045h,045h,045h,045h,045h,04fh,04fh,05fh,05fh,05fh,05fh,05fh,05fh	; b00b  EEEEEEEEOO______
	defb 040h,040h,054h,054h,054h,054h,054h,040h,0a1h,01ah,0a1h,03ah,03ah,03ah,003h,003h	; b01b  @@TTTTT@...:::..
	defb 040h,040h,040h,040h,045h,045h,05fh,05fh,0efh,0efh,0e5h,0e5h,0e5h,0efh,0e5h,0e5h	; b02b  @@@@EE__........
	defb 0efh,0efh,0feh,0feh,0e5h,0e5h,0e5h,0e5h,05fh,050h,045h,045h,045h,045h,045h,040h	; b03b  ........_PEEEEE@
	defb 05fh,05fh,05fh,05fh,050h,045h,045h,040h,01ah,0cah,0ach,0ach,0ach,0ach,0ach,0cah	; b04b  ____PEE@........
	defb 045h,054h,045h,054h,045h,045h,045h,045h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; b05b  ETETEEEE........
	defb 05eh,0e5h,05eh,0e5h,05eh,0e5h,05eh,05eh,0f1h,0f1h,01fh,01fh,01fh,0f1h,01fh,01fh	; b06b  ^.^.^.^^........
	defb 0e1h,0e1h,0e1h,0feh,0feh,0efh,0efh,0efh,01eh,01eh,0feh,0feh,0feh,0feh,0efh,0efh	; b07b  ................
	defb 05fh,0efh,0feh,0efh,0feh,0efh,0feh,0efh,001h,001h,0e1h,001h,0e1h,0e1h,0e1h,0e1h	; b08b  _...............
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0efh,0efh,0efh	; b09b  ................
	defb 0e1h,0e1h,0e1h,0f1h,0f1h,0f1h,0efh,0efh,05fh,0f5h,0f5h,005h,005h,0f5h,0f5h,0f5h	; b0ab  ........_.......
	defb 0a1h,0a1h,0afh,0afh,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h	; b0bb  ................
	defb 0a0h,0afh,0afh,05fh,05fh,05fh,05fh,05fh,054h,045h,045h,0a5h,051h,0a5h,0a5h,0a5h	; b0cb  ..._____TEE.Q...
	defb 0a5h,0a5h,0a5h,0afh,0a1h,0a1h,0a1h,0a1h,045h,045h,05fh,0a5h,0f1h,0a1h,0a1h,0a1h	; b0db  ........EE_.....
	defb 045h,045h,0f5h,0a5h,0f1h,0a1h,0a1h,0a1h,0a0h,0afh,0a5h,0a5h,05fh,05fh,05fh,05fh	; b0eb  EE..........____
	defb 0aeh,0aeh,0eah,0eah,01ah,01ah,01ah,01ah,0a1h,0a1h,0afh,0afh,0a5h,0a5h,0a5h,0a5h	; b0fb  ................
	defb 0a5h,0a5h,0a5h,0a5h,05fh,05fh,05fh,05fh,0efh,0efh,0efh,0efh,0aeh,0aeh,01ah,0a1h	; b10b  ....____........
	defb 0afh,0afh,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a0h,0afh,0afh,0a5h,0a5h,05fh	; b11b  ..............._
	defb 0afh,0afh,05fh,05fh,05fh,05fh,045h,045h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; b12b  ..____EE........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0efh,0efh,0feh,0e0h,0e0h,0e0h,0e0h,0feh	; b13b  ................
	defb 0efh,0efh,0efh,0e0h,0e0h,0e0h,0e0h,0efh,0efh,0e0h,0e0h,0e0h,0e0h,0e1h,0e1h,0e1h	; b14b  ................
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e1h,0e1h,0efh,0efh,0efh,0efh,0efh,0efh	; b15b  ................
	defb 01eh,01eh,01eh,0e0h,0e0h,0e0h,0e0h,0e0h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b16b  ................
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0efh,0efh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b17b  ................
	defb 0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; b18b  ................
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e0h,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0e0h	; b19b  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,091h,091h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b1ab  ................
	defb 090h,09eh,09eh,09eh,09eh,09eh,09eh,090h,09fh,091h,091h,091h,091h,091h,091h,091h	; b1bb  ................
	defb 0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0afh,09fh,09fh,09fh,09fh,09fh,09fh,09fh,09fh	; b1cb  ................
	defb 0e1h,0e1h,0e0h,0e0h,0e0h,0e1h,0e1h,0e1h,0e0h,0e0h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b1db  ................
	defb 0e0h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h,001h,001h,001h	; b1eb  ................
	defb 0e0h,0e0h,0e0h,0e0h,0e1h,0e1h,0e1h,001h,068h,068h,068h,068h,068h,068h,068h,060h	; b1fb  ........hhhhhhh`
	defb 0aeh,0aeh,0aeh,0aeh,0efh,0efh,0efh,0efh,068h,068h,068h,068h,068h,068h,068h,068h	; b20b  ........hhhhhhhh
	defb 050h,05fh,05fh,05fh,050h,05fh,05fh,050h,05eh,05eh,05eh,05eh,05fh,05fh,05fh,05fh	; b21b  P___P__P^^^^____
	defb 0feh,0feh,0feh,05eh,05eh,05eh,05eh,05eh,050h,05fh,05fh,05fh,05eh,05eh,05eh,05eh	; b22b  ...^^^^^P___^^^^
	defb 050h,050h,05eh,05eh,05eh,05eh,05eh,050h,05eh,05fh,05fh,05eh,05eh,05eh,05eh,05eh	; b23b  PP^^^^^P^__^^^^^
	defb 005h,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,05eh,050h	; b24b  .^^^^^^^^^^^^^^P
	defb 0feh,0efh,0efh,05eh,05eh,05eh,05eh,0e5h,05ch,06ch,06ch,06ch,06ch,06ch,06ch,05ch	; b25b  ...^^^^.\llllll\
	defb 05eh,05eh,050h,05fh,05fh,05fh,05fh,050h,050h,05fh,05fh,0feh,0feh,0feh,0e0h,05eh	; b26b  ^^P____PP__....^
	defb 050h,05fh,05fh,05fh,05fh,05eh,05eh,05eh,0c0h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h	; b27b  P____^^^........
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c0h	; b28b  ................
	defb 020h,0c2h,0c2h,020h,020h,0c2h,0c2h,0c0h,002h,0c2h,0c2h,002h,002h,0c2h,0c2h,002h	; b29b   ..  ...........
	defb 0c0h,0c2h,0c2h,020h,020h,0c2h,0c2h,020h,0efh,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; b2ab  ...  .. ........
	defb 0a5h,0a5h,0a5h,0a5h,0a5h,0afh,0a1h,0a1h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h	; b2bb  ................
	defb 0aeh,0aeh,0aeh,0aeh,0aeh,0aeh,0aeh,0aeh,01fh,00fh,0feh,0efh,0efh,0efh,0efh,0efh	; b2cb  ................
	defb 0feh,0feh,0feh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; b2db  ................
	defb 0feh,0feh,0efh,00eh,00eh,0e0h,0e0h,0e0h,0feh,0feh,0efh,0e1h,01eh,01eh,0e1h,0e1h	; b2eb  ................
	defb 01eh,0e1h,0e1h,01eh,01eh,0e1h,0e1h,01eh,0efh,0efh,0efh,0efh,0efh,0efh,0feh,0efh	; b2fb  ................
	defb 00fh,0feh,0efh,0efh,0efh,0efh,0feh,0efh,0efh,0feh,0efh,0feh,0feh,0feh,0feh,0efh	; b30b  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h,001h,0e1h,0e1h,01eh,0e1h,01eh,001h,001h,010h	; b31b  ................
	defb 01eh,01eh,01eh,01eh,010h,01eh,01eh,0e1h,010h,0f1h,01fh,0f1h,0f1h,0f1h,0f1h,0e1h	; b32b  ................
	defb 01eh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0feh,0efh,0feh,0e1h,01eh,01eh,01eh,01eh	; b33b  ................
	defb 001h,001h,001h,001h,01eh,01eh,0e1h,01eh,0e1h,0e1h,0e1h,0e1h,001h,010h,010h,010h	; b34b  ................
	defb 0e0h,0e0h,0e1h,0e1h,01eh,0e1h,01eh,0e1h,061h,016h,061h,016h,061h,016h,061h,010h	; b35b  ........a.a.a.a.
	defb 0e0h,01eh,0e1h,01eh,0e1h,0e1h,0e1h,0e1h,0e1h,0e0h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b36b  ................
	defb 0feh,0feh,0efh,0feh,0efh,0feh,0efh,0feh,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; b37b  ................
	defb 0afh,0afh,0afh,0a1h,0a1h,01ah,01ah,01ah,0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh	; b38b  ................
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh,01ah,0a1h,0a1h,0afh,0afh,0afh,0afh,0afh	; b39b  ................
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,01ah,0afh,0afh,0a1h,01ah,0a0h,0a1h,0afh,0afh,0f0h,0f0h	; b3ab  ................
	defb 01ah,0a1h,0afh,0afh,0afh,0f0h,0f0h,0f0h,0a1h,0a1h,0a1h,0a1h,0afh,0afh,0f0h,0f0h	; b3bb  ................
	defb 01ah,01ah,0a1h,0a1h,0a1h,0a1h,0e1h,0e1h,001h,001h,001h,001h,001h,001h,001h,001h	; b3cb  ................
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,001h,0e1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; b3db  ................
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0e1h,0e1h,0a1h,0a1h,0a1h,0a1h,0a1h	; b3eb  ................
	defb 001h,001h,001h,0e1h,0e1h,001h,001h,001h	; b3fb  ........

; ----------------------------------------------------------------------
; DATOS dibujos_del_panel: 188 caracteres, para el tercio de abajo
;   0xb403..0xb9e3  (1504 bytes)
DATA_dibujos_del_panel:
	defb 000h,07fh,03fh,01fh,0e0h,0e0h,0e0h,0e0h,000h,0ffh,0ffh,0ffh,000h,000h,000h,000h	; b403  ..?.............
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07eh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h	; b413  .......~........
	defb 001h,001h,001h,001h,001h,001h,000h,000h,07eh,03ch,000h,03ch,07eh,000h,000h,000h	; b423  ........~<.<~...
	defb 081h,081h,081h,081h,081h,081h,000h,000h,07eh,0c3h,000h,0c3h,081h,000h,000h,000h	; b433  ........~.......
	defb 07eh,03ch,0ffh,0c3h,081h,0ffh,0ffh,0ffh,080h,080h,080h,080h,080h,080h,0ffh,0ffh	; b443  ~<..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; b453  ................
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0fch,0f8h,0f0h,0feh,0f0h,0c0h,000h,000h,000h,000h,000h	; b463  ................
	defb 000h,000h,042h,062h,052h,04ah,046h,042h,07fh,00fh,003h,000h,000h,000h,000h,000h	; b473  ..BbRJFB........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,03fh,01fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h	; b483  .....?..........
	defb 0e0h,0e0h,0c0h,0c0h,080h,080h,080h,000h,080h,040h,000h,000h,000h,000h,000h,000h	; b493  .........@......
	defb 001h,002h,000h,000h,000h,000h,000h,000h,007h,007h,003h,003h,001h,001h,001h,000h	; b4a3  ................
	defb 000h,021h,021h,021h,02dh,033h,021h,000h,000h,0fch,080h,080h,0f8h,080h,0fch,000h	; b4b3  .!!!-3!.........
	defb 000h,080h,080h,080h,0c0h,0c0h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,040h,080h	; b4c3  ..............@.
	defb 000h,000h,000h,000h,000h,000h,002h,001h,000h,001h,001h,001h,003h,003h,007h,007h	; b4d3  ................
	defb 0f0h,0f8h,0fch,0feh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,0c0h,0f0h,0feh	; b4e3  ................
	defb 03ch,040h,03ch,002h,042h,03ch,000h,000h,000h,000h,000h,000h,000h,003h,00fh,07fh	; b4f3  <@<.B<..........
	defb 00fh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0e0h,0e0h,0e0h,0e0h,0e0h,0c0h,080h,0ffh	; b503  ..?.............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,08bh,0a9h,0a9h,053h,0ffh,0ffh,0ffh,0ffh	; b513  ...........S....
	defb 0b2h,02ah,026h,0a2h,0ffh,000h,000h,000h,0f0h,088h,088h,0f0h,0ffh,000h,000h,000h	; b523  .*&.............
	defb 0ffh,000h,000h,0ffh,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fch	; b533  ................
	defb 0ffh,0feh,0f0h,0e0h,0c0h,000h,00ch,042h,0e0h,007h,024h,076h,021h,006h,000h,000h	; b543  .......B..$v!...
	defb 007h,000h,000h,000h,000h,000h,000h,000h,0ffh,07fh,00fh,007h,003h,000h,000h,000h	; b553  ................
	defb 000h,000h,000h,000h,0ffh,000h,080h,0c0h,0ffh,03eh,008h,008h,008h,008h,00ah,000h	; b563  .........>......
	defb 0f8h,0f8h,0f0h,0e0h,0c0h,0c0h,0c0h,080h,0ech,042h,00ch,000h,000h,000h,000h,000h	; b573  .........B......
	defb 01fh,01fh,00fh,007h,003h,003h,003h,001h,080h,080h,080h,000h,000h,022h,075h,025h	; b583  ............."u%
	defb 007h,01fh,03fh,07fh,07fh,0f8h,000h,0feh,000h,000h,000h,000h,0ffh,0ceh,091h,011h	; b593  ..?.............
	defb 001h,001h,001h,000h,000h,078h,044h,044h,0ffh,03eh,020h,020h,03ch,020h,022h,000h	; b5a3  .....xDD.>  < ".
	defb 005h,072h,000h,000h,000h,000h,000h,00eh,002h,007h,0ffh,07fh,07fh,03fh,01fh,007h	; b5b3  .r...........?..
	defb 01fh,0d1h,000h,000h,000h,000h,000h,000h,078h,040h,000h,000h,000h,001h,001h,001h	; b5c3  ........x@......
	defb 000h,000h,000h,000h,000h,000h,001h,001h,080h,080h,0c0h,0c0h,0e0h,0f0h,0f8h,0f8h	; b5d3  ................
	defb 080h,080h,000h,000h,000h,00ch,002h,0ech,001h,003h,003h,003h,007h,00fh,01fh,01fh	; b5e3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,07eh,001h,001h,001h,001h,001h,001h,001h,001h	; b5f3  .......~........
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,002h,00ch,000h,0c0h,0e0h,0f0h,0feh,0ffh	; b603  ................
	defb 000h,000h,007h,004h,076h,001h,006h,0e0h,000h,000h,000h,000h,000h,000h,000h,007h	; b613  ....v...........
	defb 000h,000h,001h,003h,007h,00fh,07fh,0ffh,03fh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh	; b623  ........?.......
	defb 081h,081h,081h,081h,07eh,081h,07eh,081h,001h,081h,081h,081h,081h,081h,081h,001h	; b633  ....~.~.........
	defb 000h,000h,000h,000h,000h,080h,080h,080h,07eh,000h,000h,000h,000h,0ffh,0ffh,0ffh	; b643  ........~.......
	defb 001h,001h,000h,000h,000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh	; b653  ................
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,07fh	; b663  ................
	defb 000h,0feh,0fch,0f8h,007h,007h,007h,007h,001h,001h,001h,001h,001h,001h,001h,001h	; b673  ................
	defb 080h,080h,080h,080h,080h,080h,080h,080h,007h,007h,007h,007h,007h,007h,007h,007h	; b683  ................
	defb 001h,001h,000h,000h,000h,000h,001h,001h,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h	; b693  ................
	defb 080h,080h,000h,000h,000h,000h,080h,080h,001h,001h,000h,000h,000h,000h,0ffh,000h	; b6a3  ................
	defb 000h,0ffh,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6b3  ................
	defb 0ffh,080h,080h,080h,080h,080h,080h,080h,0ffh,080h,080h,080h,080h,080h,080h,0ffh	; b6c3  ................
	defb 0ffh,081h,081h,081h,081h,081h,081h,081h,0ffh,039h,045h,045h,045h,07dh,045h,0ffh	; b6d3  .........9EEE}E.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h,080h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b6e3  ................
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0f8h,0f8h,0f8h,0f8h,007h,003h,001h	; b6f3  ................
	defb 0ffh,03eh,008h,008h,008h,008h,0e9h,0ffh,07eh,03ch,0ffh,0c3h,081h,0ffh,0ffh,0ffh	; b703  .>......~<......
	defb 07eh,03ch,0ffh,0c3h,081h,0ffh,0ffh,0ffh,07eh,03ch,0ffh,0c3h,081h,0ffh,0ffh,0ffh	; b713  ~<......~<......
	defb 081h,07eh,056h,06ah,056h,06ah,07eh,081h,000h,010h,038h,07ch,010h,010h,010h,010h	; b723  .~VjVj~...8|....
	defb 010h,010h,010h,010h,010h,010h,010h,010h,001h,002h,000h,078h,038h,038h,048h,080h	; b733  ...........x88H.
	defb 001h,002h,004h,008h,010h,020h,040h,000h,000h,008h,00ch,0feh,00ch,008h,000h,000h	; b743  ..... @.........
	defb 000h,000h,000h,0f7h,000h,000h,000h,000h,080h,048h,038h,038h,078h,000h,002h,001h	; b753  .........H88x...
	defb 000h,040h,020h,010h,008h,004h,002h,001h,008h,008h,008h,008h,03eh,01ch,008h,000h	; b763  .@ .........>...
	defb 008h,008h,008h,008h,008h,008h,008h,008h,001h,012h,01ch,01ch,01eh,000h,040h,080h	; b773  ..............@.
	defb 000h,002h,004h,008h,010h,020h,040h,080h,000h,000h,010h,030h,07fh,030h,010h,000h	; b783  ..... @....0.0..
	defb 000h,000h,000h,000h,0efh,000h,000h,000h,080h,040h,000h,01eh,01ch,01ch,012h,001h	; b793  .........@......
	defb 080h,040h,020h,010h,008h,004h,002h,000h,080h,080h,040h,040h,020h,020h,010h,010h	; b7a3  .@ .......@@  ..
	defb 040h,040h,020h,020h,010h,010h,008h,008h,000h,000h,000h,000h,080h,040h,020h,010h	; b7b3  @@  .........@ .
	defb 008h,004h,002h,001h,000h,000h,000h,000h,000h,000h,080h,040h,020h,010h,008h,004h	; b7c3  ...........@ ...
	defb 002h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh	; b7d3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,00fh,000h	; b7e3  ................
	defb 000h,000h,000h,000h,000h,000h,0feh,000h,000h,000h,000h,000h,000h,083h,08ch,080h	; b7f3  ................
	defb 000h,000h,000h,00eh,070h,080h,000h,000h,000h,000h,000h,000h,000h,080h,083h,08ch	; b803  ....p...........
	defb 000h,000h,000h,000h,00eh,070h,080h,000h,008h,010h,020h,040h,080h,000h,000h,000h	; b813  .....p.... @....
	defb 000h,000h,000h,000h,000h,001h,002h,004h,002h,004h,008h,010h,020h,040h,080h,000h	; b823  ............ @..
	defb 000h,000h,000h,000h,000h,000h,001h,002h,010h,010h,020h,020h,040h,040h,080h,080h	; b833  ..........  @@..
	defb 004h,004h,008h,008h,010h,010h,020h,020h,000h,01eh,012h,012h,00ch,012h,012h,01eh	; b843  ......  ........
	defb 000h,01eh,012h,012h,000h,012h,012h,01eh,000h,002h,002h,002h,000h,002h,002h,002h	; b853  ................
	defb 000h,01eh,002h,002h,00ch,010h,010h,01ch,000h,01eh,002h,002h,00ch,002h,002h,01eh	; b863  ................
	defb 000h,002h,012h,012h,00ch,002h,002h,002h,000h,01ch,010h,010h,00ch,002h,002h,01eh	; b873  ................
	defb 000h,01ch,010h,010h,00ch,012h,012h,01eh,000h,01eh,012h,012h,000h,002h,002h,002h	; b883  ................
	defb 000h,01eh,012h,012h,00ch,012h,012h,01eh,000h,01eh,012h,012h,00ch,002h,002h,01eh	; b893  ................
	defb 000h,000h,000h,002h,000h,000h,002h,000h,000h,038h,044h,040h,041h,040h,044h,038h	; b8a3  .........8D@A@D8
	defb 000h,00fh,008h,008h,0e8h,00fh,008h,008h,000h,01eh,0a1h,0a1h,0a1h,021h,021h,01eh	; b8b3  .............!!.
	defb 000h,0e8h,04ch,04ah,049h,048h,048h,0e8h,000h,0beh,088h,088h,088h,088h,088h,088h	; b8c3  ..LJIHH.........
	defb 000h,039h,044h,044h,044h,07ch,044h,045h,000h,0dch,092h,092h,092h,09ch,094h,0d2h	; b8d3  .9DDD|DE........
	defb 000h,0f1h,08ah,08ah,08ah,0f2h,082h,081h,000h,0e7h,014h,014h,014h,017h,015h,0e4h	; b8e3  ................
	defb 000h,03eh,088h,088h,088h,008h,008h,088h,000h,00fh,008h,008h,008h,00fh,008h,008h	; b8f3  .>..............
	defb 000h,00fh,090h,090h,090h,010h,010h,00fh,000h,01ch,088h,088h,088h,088h,088h,01ch	; b903  ................
	defb 000h,089h,0c8h,0a8h,098h,088h,088h,088h,000h,0f0h,040h,040h,040h,040h,040h,040h	; b913  ..........@@@@@@
	defb 01eh,011h,011h,011h,011h,011h,01eh,000h,039h,045h,045h,045h,045h,07dh,045h,000h	; b923  ........9EEEE}E.
	defb 013h,094h,054h,034h,014h,014h,013h,000h,0cfh,028h,008h,0efh,028h,028h,0cfh,000h	; b933  ..T4.....(..((..
	defb 078h,044h,044h,044h,078h,050h,04ch,000h,001h,001h,001h,001h,001h,001h,001h,000h	; b943  xDDDxPL.........
	defb 0f2h,002h,002h,0e2h,002h,002h,001h,000h,013h,012h,012h,013h,012h,012h,0e3h,000h	; b953  ................
	defb 0e4h,004h,004h,0c4h,004h,004h,0e7h,000h,000h,000h,000h,000h,000h,000h,0c0h,000h	; b963  ................
	defb 000h,03ch,042h,042h,042h,042h,042h,03ch,000h,008h,008h,008h,008h,008h,008h,008h	; b973  .<BBBBB<........
	defb 000h,03ch,042h,002h,03ch,040h,040h,07eh,000h,03ch,042h,002h,00ch,002h,042h,03ch	; b983  .<B.<@@~.<B...B<
	defb 000h,00ch,014h,024h,044h,044h,07eh,004h,000h,07eh,040h,040h,07ch,002h,042h,03ch	; b993  ...$DD~..~@@|.B<
	defb 000h,03ch,042h,040h,07ch,042h,042h,03ch,000h,07eh,042h,004h,008h,008h,008h,008h	; b9a3  .<B@|BB<.~B.....
	defb 000h,03ch,042h,042h,03ch,042h,042h,03ch,000h,03ch,042h,042h,03eh,002h,042h,03ch	; b9b3  .<BB<BB<.<BB>.B<
	defb 000h,000h,008h,000h,000h,000h,008h,000h,001h,001h,001h,001h,001h,001h,001h,0ffh	; b9c3  ................
	defb 0ffh,081h,081h,081h,081h,081h,081h,081h,0ffh,081h,081h,081h,081h,081h,081h,0ffh	; b9d3  ................

; ----------------------------------------------------------------------
; DATOS colores_del_panel: De los 137 primeros, ocho bytes cada uno
;   0xb9e3..0xbe2b  (1096 bytes)
DATA_colores_del_panel:
	defb 001h,0f7h,0f7h,0f7h,074h,074h,074h,074h,001h,0f0h,0f0h,0f0h,004h,004h,004h,007h	; b9e3  ....tttt........
	defb 001h,0f0h,0f0h,0f0h,040h,040h,040h,047h,001h,0f0h,0f0h,0f0h,040h,040h,040h,074h	; b9f3  ....@@@G....@@@t
	defb 074h,074h,074h,074h,074h,074h,074h,074h,0e6h,0e6h,006h,016h,016h,007h,004h,004h	; ba03  tttttttt........
	defb 074h,074h,074h,074h,074h,074h,004h,004h,0eah,0aeh,00ah,0a1h,0a1h,007h,004h,004h	; ba13  tttttt..........
	defb 0ech,0ech,0c0h,0c1h,0c1h,070h,040h,040h,074h,074h,074h,074h,074h,074h,040h,040h	; ba23  .....p@@tttttt@@
	defb 001h,001h,001h,001h,001h,001h,001h,001h,074h,074h,074h,074h,074h,074h,074h,074h	; ba33  ........tttttttt
	defb 040h,040h,040h,040h,041h,041h,041h,041h,041h,041h,041h,001h,001h,001h,001h,001h	; ba43  @@@@AAAAAAA.....
	defb 001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,041h,041h,041h,001h,001h,001h,001h,001h	; ba53  ........AAA.....
	defb 040h,040h,040h,040h,041h,041h,041h,041h,004h,004h,004h,004h,004h,004h,004h,004h	; ba63  @@@@AAAA........
	defb 041h,041h,041h,041h,041h,041h,041h,001h,0a1h,0a1h,001h,001h,001h,001h,001h,001h	; ba73  AAAAAAA.........
	defb 0a1h,0a1h,001h,001h,001h,001h,001h,001h,041h,041h,041h,041h,041h,041h,041h,001h	; ba83  ........AAAAAAA.
	defb 001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h	; ba93  ................
	defb 001h,041h,041h,041h,041h,041h,041h,041h,001h,001h,001h,001h,001h,001h,0a1h,0a1h	; baa3  .AAAAAAA........
	defb 001h,001h,001h,001h,001h,001h,0a1h,0a1h,001h,041h,041h,041h,041h,041h,041h,041h	; bab3  .........AAAAAAA
	defb 041h,041h,041h,041h,040h,040h,040h,040h,001h,001h,001h,001h,001h,041h,041h,041h	; bac3  AAAA@@@@.....AAA
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,001h,001h,001h,001h,001h,001h,041h,041h,041h	; bad3  .............AAA
	defb 041h,041h,041h,041h,040h,040h,040h,040h,074h,074h,074h,074h,074h,07eh,07eh,0e0h	; bae3  AAAA@@@@ttttt~~.
	defb 040h,040h,040h,040h,040h,00eh,00eh,00eh,0f4h,0f4h,0f4h,0f4h,040h,0e0h,0e0h,0e0h	; baf3  @@@@@.......@...
	defb 0f4h,0f4h,0f4h,0f4h,040h,00eh,00eh,00eh,0f4h,0f4h,0f4h,0f4h,040h,00eh,00eh,00eh	; bb03  ....@.......@...
	defb 010h,00fh,00fh,0f0h,004h,004h,004h,004h,040h,040h,040h,040h,040h,040h,041h,041h	; bb13  ........@@@@@@AA
	defb 040h,041h,041h,041h,041h,001h,0f1h,0f1h,041h,0f1h,0f1h,0f1h,0f1h,0f1h,001h,001h	; bb23  @AAAA...A.......
	defb 041h,001h,001h,001h,001h,001h,001h,001h,040h,041h,041h,041h,041h,001h,001h,001h	; bb33  A.......@AAAA...
	defb 004h,004h,004h,004h,040h,004h,014h,014h,040h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,004h	; bb43  ....@...@.......
	defb 041h,041h,041h,041h,041h,041h,041h,041h,0f1h,0f1h,0f1h,001h,001h,001h,001h,001h	; bb53  AAAAAAAA........
	defb 041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,041h,001h,001h,0f1h,0f1h,0f1h	; bb63  AAAAAAAAAAA.....
	defb 051h,051h,051h,051h,051h,05fh,005h,05fh,005h,005h,005h,005h,050h,0f5h,0f5h,0f5h	; bb73  QQQQQ_._....P...
	defb 045h,045h,045h,005h,005h,0f5h,0f5h,0f5h,040h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,004h	; bb83  EEE.....@.......
	defb 0f1h,0f1h,001h,001h,001h,001h,001h,0f1h,0f5h,0f5h,050h,051h,051h,051h,051h,051h	; bb93  ..........PQQQQQ
	defb 0f5h,0f5h,005h,005h,005h,005h,005h,005h,0f5h,0f5h,005h,005h,005h,045h,045h,045h	; bba3  .............EEE
	defb 004h,004h,004h,004h,004h,004h,074h,074h,041h,041h,041h,041h,041h,041h,041h,041h	; bbb3  ......ttAAAAAAAA
	defb 0f1h,0f1h,001h,001h,001h,0f1h,0f1h,0f1h,041h,041h,041h,041h,041h,041h,041h,041h	; bbc3  ........AAAAAAAA
	defb 004h,004h,004h,004h,004h,004h,004h,074h,074h,074h,074h,074h,074h,074h,074h,074h	; bbd3  .......ttttttttt
	defb 041h,041h,040h,040h,040h,040h,040h,040h,0f1h,0f1h,001h,041h,041h,041h,041h,040h	; bbe3  AA@@@@@@...AAAA@
	defb 001h,001h,0f1h,0f1h,0f1h,0f1h,0f1h,041h,001h,001h,001h,001h,001h,001h,001h,041h	; bbf3  .......A.......A
	defb 001h,001h,041h,041h,041h,041h,041h,040h,041h,047h,047h,047h,047h,047h,047h,040h	; bc03  ..AAAAA@AGGGGGG@
	defb 07fh,096h,096h,096h,069h,096h,069h,07eh,074h,074h,074h,074h,074h,074h,074h,074h	; bc13  ....i.i~tttttttt
	defb 001h,001h,001h,001h,001h,0f1h,0f1h,0f1h,074h,004h,004h,004h,004h,0e0h,0e0h,0e0h	; bc23  ........t.......
	defb 074h,074h,004h,004h,004h,0e0h,0e0h,0e0h,001h,0f0h,0f0h,0f0h,040h,040h,047h,047h	; bc33  tt..........@@GG
	defb 001h,0f0h,0f0h,0f0h,040h,040h,070h,001h,001h,0f0h,0f0h,0f0h,040h,040h,047h,047h	; bc43  ....@@p.....@@GG
	defb 001h,0f5h,0f5h,0f5h,054h,054h,054h,054h,074h,074h,074h,074h,074h,074h,074h,074h	; bc53  ....TTTTtttttttt
	defb 074h,074h,074h,074h,074h,074h,074h,074h,054h,054h,054h,054h,054h,054h,054h,054h	; bc63  ttttttttTTTTTTTT
	defb 074h,074h,004h,004h,004h,004h,074h,074h,001h,070h,004h,040h,004h,004h,070h,001h	; bc73  tt....tt.p.@..p.
	defb 074h,074h,004h,004h,004h,004h,074h,074h,074h,074h,004h,004h,004h,004h,070h,00eh	; bc83  tt....tttt....p.
	defb 001h,070h,004h,004h,004h,004h,070h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; bc93  .p....p.........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; bca3  ................
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,040h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h	; bcb3  ........@......@
	defb 0e0h,070h,040h,040h,040h,0e0h,0e0h,0e0h,074h,074h,040h,040h,040h,0e0h,0e0h,0e0h	; bcc3  .p@@@...tt@@@...
	defb 001h,070h,040h,040h,040h,0e0h,0e0h,0e0h,045h,045h,045h,045h,045h,05eh,05eh,05eh	; bcd3  .p@@@...EEEEE^^^
	defb 040h,0f4h,0f4h,0f4h,0f4h,0f4h,0f4h,040h,0f8h,0f8h,080h,089h,089h,070h,040h,040h	; bce3  @......@.....p@@
	defb 0fah,0fah,0a0h,0abh,0abh,070h,040h,040h,0f2h,0f2h,020h,023h,023h,070h,040h,040h	; bcf3  .....p@@.. ##p@@
	defb 07fh,08ah,08ah,08ah,08ah,08ah,08ah,076h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; bd03  .......v........
	defb 0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h,0a1h,0a1h,0a1h,0a1h	; bd13  ................
	defb 0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,001h	; bd23  ................
	defb 001h,001h,001h,08fh,001h,001h,001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h,0a1h	; bd33  ................
	defb 001h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h	; bd43  ................
	defb 0a1h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,001h,0a1h,0a1h	; bd53  ................
	defb 001h,0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,001h,001h,0a1h,0a1h,0a1h,0a1h,0a1h,001h	; bd63  ................
	defb 001h,001h,001h,001h,08fh,001h,001h,001h,0a1h,0a1h,001h,0a1h,0a1h,0a1h,0a1h,0a1h	; bd73  ................
	defb 0a1h,0a1h,0a1h,0f1h,0a1h,0a1h,0a1h,001h,021h,021h,021h,021h,021h,021h,021h,021h	; bd83  ........!!!!!!!!
	defb 031h,031h,031h,031h,031h,031h,031h,031h,001h,001h,001h,001h,021h,021h,021h,021h	; bd93  11111111....!!!!
	defb 021h,021h,021h,021h,001h,001h,001h,001h,001h,001h,031h,031h,031h,031h,031h,031h	; bda3  !!!!......111111
	defb 031h,031h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,021h	; bdb3  11.............!
	defb 001h,001h,001h,001h,001h,001h,001h,021h,001h,001h,001h,001h,001h,001h,031h,001h	; bdc3  .......!......1.
	defb 001h,001h,001h,001h,001h,001h,031h,001h,001h,001h,001h,001h,001h,021h,021h,021h	; bdd3  ......1......!!!
	defb 001h,001h,001h,021h,021h,021h,001h,001h,001h,001h,001h,001h,001h,031h,031h,031h	; bde3  ...!!!.......111
	defb 001h,001h,001h,001h,031h,031h,031h,001h,021h,021h,021h,021h,021h,001h,001h,001h	; bdf3  ....111.!!!!!...
	defb 001h,001h,001h,001h,001h,021h,021h,021h,031h,031h,031h,031h,031h,031h,031h,001h	; be03  .....!!!1111111.
	defb 001h,001h,001h,001h,001h,001h,031h,031h,021h,021h,021h,021h,021h,021h,021h,021h	; be13  ......11!!!!!!!!
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; be23  11111111

; ----------------------------------------------------------------------
; DATOS colores_lisos_del_panel: De 46 mas: un color por caracter
;   0xbe2b..0xbe59  (46 bytes)
DATA_colores_lisos_del_panel:
	defb 061h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,01eh,01eh,01eh,01eh	; be2b  a...............
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; be3b  ................
	defb 01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; be4b  ..............

; ----------------------------------------------------------------------
; DATOS colores_de_mas: Cinco bytes que no se leen
;   0xbe59..0xbe5e  (5 bytes)
DATA_colores_de_mas:
	defb 01eh,01eh,0c1h,0c1h,0c1h	; be59

; ----------------------------------------------------------------------
; DATOS musica_titulo_a: La portada, voz A
;   0xbe5e..0xbeba  (92 bytes)
DATA_musica_titulo_a:
	defb 08bh,000h,08ah,001h,06ah,082h,014h,02bh,082h,046h,034h,082h,014h,080h,082h,00ah	; be5e  ....j..+.F4.....
	defb 02bh,030h,032h,035h,034h,034h,030h,082h,046h,032h,082h,014h,080h,082h,00ah,032h	; be6e  +025440.F2.....2
	defb 032h,034h,035h,034h,034h,02fh,032h,082h,03ch,030h,082h,014h,080h,082h,00ah,030h	; be7e  24544/2.<0.....0
	defb 02fh,030h,039h,039h,03bh,03bh,082h,050h,03ch,082h,014h,030h,082h,004h,025h,026h	; be8e  /099;;.P<..0..%&
	defb 027h,028h,029h,02ah,02bh,02ch,02dh,02eh,02fh,030h,031h,032h,033h,034h,035h,036h	; be9e  '()*+,-./0123456
	defb 037h,038h,039h,03ah,03bh,082h,01eh,03ch,082h,014h,080h,08ch	; beae  789:;..<....

; ----------------------------------------------------------------------
; DATOS musica_titulo_b: Voz B
;   0xbeba..0xbf16  (92 bytes)
DATA_musica_titulo_b:
	defb 08bh,000h,08ah,001h,06ah,082h,014h,024h,082h,046h,02bh,082h,014h,080h,082h,00ah	; beba  ....j..$.F+.....
	defb 028h,02bh,02bh,030h,030h,030h,02bh,082h,046h,02ch,082h,014h,080h,082h,00ah,02fh	; beca  (++000+.F,...../
	defb 02fh,02ch,02dh,02fh,02fh,02ch,02ch,082h,03ch,02dh,082h,014h,080h,082h,00ah,02dh	; beda  /,-//,,.<-.....-
	defb 02ch,02dh,035h,035h,032h,032h,082h,050h,034h,082h,014h,01ch,082h,004h,01dh,01eh	; beea  ,-5522.P4.......
	defb 01fh,020h,021h,022h,023h,024h,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh	; befa  . !"#$%&'()*+,-.
	defb 02fh,030h,031h,032h,033h,082h,01eh,034h,082h,014h,080h,08ch	; bf0a  /0123..4....

; ----------------------------------------------------------------------
; DATOS musica_titulo_c: Voz C
;   0xbf16..0xbf7b  (101 bytes)
DATA_musica_titulo_c:
	defb 08bh,000h,08ah,001h,06ch,082h,00ah,080h,080h,082h,005h,018h,080h,013h,080h,018h	; bf16  ....l...........
	defb 080h,01ah,080h,01ch,080h,01ah,080h,018h,080h,013h,080h,018h,080h,013h,080h,018h	; bf26  ................
	defb 080h,01ah,080h,01ch,080h,01ah,080h,018h,080h,013h,080h,08bh,001h,01ah,080h,014h	; bf36  ................
	defb 080h,01ah,080h,01ch,080h,01dh,080h,01ch,080h,01ah,080h,014h,080h,08ch,018h,080h	; bf46  ................
	defb 01ch,080h,021h,080h,023h,080h,024h,080h,023h,080h,021h,080h,01ch,080h,021h,080h	; bf56  ..!.#.$.#.!...!.
	defb 01ch,080h,021h,080h,023h,080h,024h,080h,023h,080h,021h,080h,01ch,080h,082h,050h	; bf66  ..!.#.$.#.!....P
	defb 024h,082h,0a2h,080h,08ch	; bf76

; ----------------------------------------------------------------------
; DATOS musica_prueba_a: Prueba superada, voz A
;   0xbf7b..0xbf9b  (32 bytes)
DATA_musica_prueba_a:
	defb 08ah,001h,070h,084h,088h,013h,082h,015h,031h,082h,007h,031h,032h,031h,082h,015h	; bf7b  ..p.....1..121..
	defb 034h,082h,007h,034h,036h,034h,037h,080h,036h,082h,02ah,034h,082h,015h,080h,08fh	; bf8b  4..4647.6.*4....

; ----------------------------------------------------------------------
; DATOS musica_prueba_b: Voz B
;   0xbf9b..0xbfbb  (32 bytes)
DATA_musica_prueba_b:
	defb 08ah,001h,070h,084h,088h,013h,082h,015h,02dh,082h,007h,02dh,02fh,02dh,082h,015h	; bf9b  ..p.....-..-/-..
	defb 031h,082h,007h,031h,032h,031h,034h,080h,032h,082h,02ah,031h,082h,015h,080h,08fh	; bfab  1..1214.2.*1....

; ----------------------------------------------------------------------
; DATOS musica_prueba_c: Voz C
;   0xbfbb..0xbfdb  (32 bytes)
DATA_musica_prueba_c:
	defb 08ah,001h,070h,084h,088h,013h,082h,015h,028h,082h,007h,028h,02ah,028h,082h,015h	; bfbb  ..p.....(..(*(..
	defb 02dh,082h,007h,02dh,02dh,02dh,031h,080h,02dh,082h,02ah,02dh,082h,015h,080h,08fh	; bfcb  -..---1.-.*-....

; ----------------------------------------------------------------------
; DATOS musica_punto_a: Un punto de control o un aeropuerto, voz A
;   0xbfdb..0xbfe7  (12 bytes)
DATA_musica_punto_a:
	defb 08ah,001h,06ah,082h,004h,02bh,02dh,02fh,030h,032h,037h,08fh	; bfdb  ..j..+-/027.

; ----------------------------------------------------------------------
; DATOS musica_punto_b: Voz B
;   0xbfe7..0xbff3  (12 bytes)
DATA_musica_punto_b:
	defb 08ah,001h,06ah,082h,004h,028h,029h,02bh,02dh,02fh,034h,08fh	; bfe7  ..j..()+-/4.

; ----------------------------------------------------------------------
; DATOS musica_punto_c: Voz C
;   0xbff3..0xbfff  (12 bytes)
DATA_musica_punto_c:
	defb 08ah,001h,06ah,082h,004h,024h,026h,028h,029h,02bh,030h,08fh	; bff3  ..j..$&()+0.

; ----------------------------------------------------------------------
; DATOS relleno: Un cero
;   0xbfff..0xc000  (1 bytes)
DATA_relleno:
	defb 000h	; bfff
