// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ContratoDePagoAPlazoFijo
 * @dev Este contrato retiene fondos de un deudor y los libera al acreedor.
 * El deudor debe depositar los fondos. El acreedor puede retirarlos después de la fecha límite.
 * Si el deudor paga, puede reclamar un reembolso. Si no paga, se aplica una penalidad.
 */
contract ContratoDePagoAPlazoFijo {

    // --- Variables del Contrato (serán rellenadas por Python) ---
    address public acreedor = {{ direccion_acreedor | tojson }};
    address public deudor = {{ direccion_deudor | tojson }};
    uint256 public montoAdeudado = {{ monto_a_pagar_wei }} wei;
    uint256 public fechaLimite = {{ fecha_limite }};
    uint256 public penalizacionPorcentaje = {{ penalizacion }};

    // --- Estado del Contrato ---
    bool public fondosDepositados = false;
    bool public pagoLiberado = false;

    // --- Eventos para seguimiento ---
    event FondosDepositados(uint amount);
    event PagoRetirado(address to, uint amount);

    // --- Modificadores de Acceso ---
    modifier soloDeudor() {
        require(msg.sender == deudor, "Solo el deudor puede realizar esta accion");
        _;
    }

    modifier soloAcreedor() {
        require(msg.sender == acreedor, "Solo el acreedor puede realizar esta accion");
        _;
    }

    /**
     * @dev El deudor llama a esta función para depositar el monto adeudado en el contrato.
     * Debe enviar la cantidad exacta en la transacción.
     */
    function depositarFondos() public payable soloDeudor {
        require(!fondosDepositados, "Los fondos ya fueron depositados.");
        require(msg.value == montoAdeudado, "Debe depositar el monto exacto.");
        fondosDepositados = true;
        emit FondosDepositados(msg.value);
    }

    /**
     * @dev El acreedor llama a esta función para retirar el pago DESPUÉS de la fecha límite.
     * Si el deudor no depositó los fondos a tiempo, el acreedor no puede retirar.
     */
    function retirarPago() public soloAcreedor {
        require(block.timestamp >= fechaLimite, "La fecha limite aun no ha pasado.");
        require(fondosDepositados, "El deudor no ha depositado los fondos.");
        require(!pagoLiberado, "El pago ya fue retirado.");

        pagoLiberado = true;
        uint256 montoARetirar = montoAdeudado;
        
        // Se transfiere el monto al acreedor
        (bool success, ) = acreedor.call{value: montoARetirar}("");
        require(success, "La transferencia fallo.");

        emit PagoRetirado(acreedor, montoARetirar);
    }

    /**
    * @dev Función para calcular la penalización. A modo de ejemplo, es un % simple.
    * En un caso real, podría ser un monto fijo o más complejo.
    */
    function calcularMontoConPenalidad() public view returns (uint256) {
        if (block.timestamp > fechaLimite && !fondosDepositados) {
            return montoAdeudado + (montoAdeudado * penalizacionPorcentaje / 100);
        }
        return montoAdeudado;
    }
}