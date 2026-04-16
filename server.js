const express = require('express');
const sql = require('mssql');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
app.use(cors());
app.use(bodyParser.json());
app.use(express.static(__dirname));

const config = {
    server: 'localhost\\SQLEXPRESS',
    database: 'LimpiezaPublicaMatamoros',
    options: {
        encrypt: false,
        trustServerCertificate: true,
        enableArithAbort: true,
        trustedConnection: true
    }
};

let pool;

async function conectarDB() {
    try {
        pool = await sql.connect(config);
        console.log('Conectado a SQL Server exitosamente');
    } catch (err) {
        console.error('Error al conectar con SQL Server:', err);
    }
}

app.get('/api/tipos-unidad', async (req, res) => {
    try {
        const result = await pool.request().query('SELECT id_tipo, nombre FROM TIPO_UNIDAD');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/api/unidades/:tipoId', async (req, res) => {
    try {
        const result = await pool.request()
            .input('id_tipo', sql.Int, req.params.tipoId)
            .execute('sp_ObtenerUnidadesPorTipo');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/api/despachadores', async (req, res) => {
    try {
        const result = await pool.request().query('SELECT id_despachador, nombre FROM DESPACHADOR');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/api/choferes', async (req, res) => {
    try {
        const result = await pool.request().query('SELECT id_chofer, nombre FROM CHOFER');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/api/rutas', async (req, res) => {
    try {
        const result = await pool.request().query('SELECT id_ruta, nombre FROM RUTAS');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/api/colonias/:rutaId', async (req, res) => {
    try {
        const result = await pool.request()
            .input('id_ruta', sql.Int, req.params.rutaId)
            .execute('sp_ObtenerColoniasPorRuta');
        res.json(result.recordset);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.get('/api/nuevo-folio', async (req, res) => {
    try {
        const result = await pool.request().execute('sp_ObtenerNuevoFolio');
        res.json({ folio: result.recordset[0].ultimo_folio });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.post('/api/guardar', async (req, res) => {
    try {
        const data = req.body;
        
        const result = await pool.request()
            .input('id_folio', sql.Int, data.id_folio)
            .input('fecha_orden', sql.Date, data.fecha_orden)
            .input('fecha_captura', sql.DateTime, data.fecha_captura)
            .input('turno', sql.Int, data.turno)
            .input('id_tipo_unidad', sql.Int, data.tipo_unidad)
            .input('id_unidad', sql.Int, data.no_unidad)
            .input('id_ruta', sql.Int, data.ruta)
            .input('id_chofer', sql.Int, data.chofer)
            .input('id_despachador', sql.Int, data.despachador)
            .input('cantidad_kg', sql.Decimal(10, 2), data.cantidad_kg || 0)
            .input('ruta_terminada_porcentaje', sql.Decimal(5, 2), data.ruta_terminada || 0)
            .input('comentarios', sql.NVarChar(500), data.comentarios || '')
            .input('num_puches', sql.Int, data.num_puches || 0)
            .input('km_salir', sql.Decimal(10, 2), data.km_salir || 0)
            .input('km_entrar', sql.Decimal(10, 2), data.km_entrar || 0)
            .input('total_km', sql.Decimal(10, 2), data.total_km || 0)
            .input('diesel_iniciar', sql.Decimal(10, 2), data.diesel_iniciar || 0)
            .input('diesel_terminar', sql.Decimal(10, 2), data.diesel_terminar || 0)
            .input('diesel_cargado', sql.Decimal(10, 2), data.diesel_cargado || 0)
            .input('anio', sql.Int, data.anio)
            .input('mes', sql.Int, data.mes)
            .input('dia', sql.Int, data.dia)
            .input('colonias', sql.Int, data.colonias_total || 0)
            .input('suma_porcentaje_atendida', sql.Decimal(5, 2), parseFloat(data.suma_porcentaje) || 0)
            .input('porcentaje_realizado', sql.Decimal(5, 2), parseFloat(data.porcentaje_efectividad) || 0)
            .input('usuario', sql.NVarChar(100), data.usuario)
            .execute('sp_GuardarDetalleDiario');
        
        const idRegistro = result.recordset[0].id_registro;
        
        if (data.colonias_porcentajes && data.colonias_porcentajes.length > 0) {
            for (const col of data.colonias_porcentajes) {
                await pool.request()
                    .input('id_registro', sql.Int, idRegistro)
                    .input('id_colonia', sql.Int, col.id_colonia)
                    .input('porcentaje_realizado', sql.Decimal(5, 2), col.porcentaje)
                    .query('INSERT INTO DETALLE_COLONIAS (id_registro, id_colonia, porcentaje_realizado) VALUES (@id_registro, @id_colonia, @porcentaje_realizado)');
            }
        }
        
        res.json({ success: true, id_registro: idRegistro });
    } catch (err) {
        console.error('Error al guardar:', err);
        res.status(500).json({ error: err.message });
    }
});

const PORT = 3000;

conectarDB().then(() => {
    app.listen(PORT, () => {
        console.log(`Servidor corriendo en http://localhost:${PORT}`);
        console.log('Abre index.html en tu navegador para usar el sistema');
    });
});
