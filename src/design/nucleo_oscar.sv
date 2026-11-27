module nucleo_oscar (
    input logic clk,
    input logic rst,

    // Entradas que vienen de Luis Gabriel.
    input logic start,
    input logic restart,
    input logic [1:0] producto_sel,
    input logic [2:0] cantidad_monedas,

    // Salidas que van hacia Nathan.
    output logic [3:0] producto,
    output logic [9:0] credito,
    output logic [9:0] resultado,
    output logic [1:0] modo,
    output logic entregar,
    output logic devolver,
    output logic [2:0] agotados,

    output logic [7:0] estado_debug
);

    // Señales que vienen de la FSM.
    logic cargar_compra;
    logic limpiar_compra;
    logic calcular;
    logic descontar;
    logic devolver_fsm;

    // Señales que necesita la FSM para decidir.
    logic seleccion_valida;
    logic resultado_valido;
    logic alcanza;
    logic disponible;
    logic inicio_compra;

    // Guardamos lo que se escogio al apretar START.
    logic [1:0] producto_guardado;
    logic [2:0] monedas_guardadas;

    // Datos de la compra.
    logic [9:0] precio;
    logic [9:0] vuelto;
    logic [9:0] faltante;

    // Cantidades que quedan de cada producto.
    logic [1:0] cantidad_a;
    logic [1:0] cantidad_b;
    logic [1:0] cantidad_c;

    // Revisamos si se puede empezar una compra.
    always_comb begin
        seleccion_valida = (producto_sel != 2'b11);
        inicio_compra = limpiar_compra && start && seleccion_valida;
    end

    // Guardamos los DIP cuando empieza una compra.
    always_ff @(posedge clk) begin
        if (rst) begin
            producto_guardado <= 2'd0;
            monedas_guardadas <= 3'd0;
        end else if (inicio_compra) begin
            producto_guardado <= producto_sel;
            monedas_guardadas <= cantidad_monedas;
        end
    end

    // Conectamos la maquina de estados.
    control_fsm fsm (
        .clk(clk),
        .rst(rst),
        .start(start),
        .restart(restart),
        .seleccion_valida(seleccion_valida),
        .resultado_valido(resultado_valido),
        .alcanza(alcanza),
        .disponible(disponible),
        .cargar_compra(cargar_compra),
        .limpiar_compra(limpiar_compra),
        .calcular(calcular),
        .descontar(descontar),
        .entregar(),
        .devolver(devolver_fsm),
        .estado_debug(estado_debug)
    );

    // Aqui guardamos el producto, el precio y la plata.
    registros_compra registros (
        .clk(clk),
        .rst(rst),
        .limpiar_compra(limpiar_compra),
        .cargar_compra(cargar_compra),
        .producto_sel(producto_guardado),
        .cantidad_monedas(monedas_guardadas),
        .producto(producto),
        .precio(precio),
        .credito(credito)
    );

    // Hacemos la cuenta para saber si alcanza la plata.
    aritmetica_compra aritmetica (
        .clk(clk),
        .rst(rst),
        .limpiar_compra(limpiar_compra),
        .calcular(calcular),
        .credito(credito),
        .precio(precio),
        .alcanza(alcanza),
        .vuelto(vuelto),
        .faltante(faltante),
        .resultado_valido(resultado_valido)
    );

    // Revisamos cuanto producto queda.
    inventario productos (
        .clk(clk),
        .rst(rst),
        .descontar(descontar),
        .producto(producto),
        .cantidad_a(cantidad_a),
        .cantidad_b(cantidad_b),
        .cantidad_c(cantidad_c),
        .disponible(disponible),
        .agotados(agotados)
    );

    // Guardamos el resultado para que no desaparezca.
    always_ff @(posedge clk) begin
        if (rst) begin
            resultado <= 10'd0;
            entregar  <= 1'b0;
            devolver  <= 1'b0;
        end

        // Borramos el resultado al empezar otra compra
        // o al usar RESTART despues de una entrega.
        else if (inicio_compra || ((entregar || devolver) && restart)) begin
            resultado <= 10'd0;
            entregar  <= 1'b0;
            devolver  <= 1'b0;
        end

        // Si entregamos, guardamos el vuelto.
        else if (descontar) begin
            resultado <= vuelto;
            entregar  <= 1'b1;
            devolver  <= 1'b0;
        end

        // Si no se puede comprar, devolvemos toda la plata.
        else if (devolver_fsm) begin
            resultado <= credito;
            entregar  <= 1'b0;
            devolver  <= 1'b1;
        end
    end

    // Por ahora mostramos el resultado o apagamos el display.
    always_comb begin
        if (entregar || devolver)
            modo = 2'b10;
        else
            modo = 2'b11;
    end

endmodule
