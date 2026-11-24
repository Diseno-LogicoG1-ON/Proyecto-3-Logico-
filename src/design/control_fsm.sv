module control_fsm (
    input logic clk,
    input logic rst,

    input logic start,             // Pulso para empezar una compra.
    input logic restart,           // Pulso para empezar otra despues de entregar.
    input logic seleccion_valida,  // Dice si se escogio A, B o C.

    input logic resultado_valido,  // La cuenta ya esta lista.
    input logic alcanza,           // Dice si alcanza la plata.
    input logic disponible,        // Dice si queda producto.

    output logic cargar_compra,
    output logic limpiar_compra,
    output logic calcular,
    output logic descontar,
    output logic entregar,
    output logic devolver,

    output logic [7:0] estado_debug
);

    // Cada estado tiene su propio bit en 1.
    // Eso es lo que significa one-hot.
    typedef enum logic [7:0] {
        REPOSO   = 8'b00000001,
        CARGAR   = 8'b00000010,
        CALCULAR = 8'b00000100,
        ESPERAR  = 8'b00001000,
        REVISAR  = 8'b00010000,
        ENTREGAR = 8'b00100000,
        MOSTRAR  = 8'b01000000,
        DEVOLVER = 8'b10000000
    } estado_t;

    estado_t estado;
    logic [7:0] siguiente;

    // Cambiamos de estado con el flanco positivo del reloj.
    always_ff @(posedge clk) begin
        if (rst) begin
            estado <= REPOSO;
        end else begin
            case (siguiente)
                REPOSO:   estado <= REPOSO;
                CARGAR:   estado <= CARGAR;
                CALCULAR: estado <= CALCULAR;
                ESPERAR:  estado <= ESPERAR;
                REVISAR:  estado <= REVISAR;
                ENTREGAR: estado <= ENTREGAR;
                MOSTRAR:  estado <= MOSTRAR;
                DEVOLVER: estado <= DEVOLVER;

                // Si sale un estado que no corresponde, volvemos al inicio.
                default: estado <= REPOSO;
            endcase
        end
    end

    // Aqui decidimos cual es el siguiente estado.
    always_comb begin

        // Nos quedamos en reposo si no hay una compra nueva.
        // Tambien volvemos aqui despues de devolver o al usar RESTART.
        siguiente[0] =
            (estado[0] && !(start && seleccion_valida)) ||
            (estado[6] && restart) ||
            estado[7];

        // Si llega START y el producto es valido, vamos a guardar.
        siguiente[1] =
            estado[0] && start && seleccion_valida;

        // Despues de guardar la compra, hacemos la cuenta.
        siguiente[2] = estado[1];

        // Esperamos hasta que nos digan que la cuenta esta lista.
        siguiente[3] =
            estado[2] ||
            (estado[3] && !resultado_valido);

        // Ya podemos revisar si alcanza y si queda producto.
        siguiente[4] =
            estado[3] && resultado_valido;

        // Si ambas cosas se cumplen, entregamos.
        siguiente[5] =
            estado[4] && alcanza && disponible;

        // Despues de entregar, mantenemos la indicacion hasta RESTART.
        siguiente[6] =
            estado[5] ||
            (estado[6] && !restart);

        // Si falta plata o no queda producto, devolvemos todo.
        siguiente[7] =
            estado[4] && (!alcanza || !disponible);
    end

    // Cada estado activa lo que necesitamos hacer.
    always_comb begin

        // En reposo borramos los datos de la compra anterior.
        // Esto no borra el inventario.
        limpiar_compra = estado[0];

        // Primero guardamos la compra y luego pedimos la cuenta.
        cargar_compra = estado[1];
        calcular      = estado[2];

        // Quitamos una unidad solamente durante este estado.
        descontar = estado[5];

        // Dejamos encendida la entrega mientras mostramos el resultado.
        entregar = estado[5] || estado[6];

        // Avisamos durante un ciclo que hay que devolver la plata.
        devolver = estado[7];

        // Esto nos ayuda a ver el estado en la simulacion.
        estado_debug = estado;
    end

endmodule