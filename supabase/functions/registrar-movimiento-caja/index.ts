// Edge Function: registrar-movimiento-caja
// Método: POST
// Descripción: Registra un movimiento de caja (apertura, ingreso, salida, cierre)

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // Crear cliente de Supabase
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      {
        global: {
          headers: { Authorization: req.headers.get('Authorization')! },
        },
      }
    )

    // Verificar autenticación
    const {
      data: { user },
      error: authError,
    } = await supabaseClient.auth.getUser()

    if (authError || !user) {
      return new Response(
        JSON.stringify({ error: 'No autorizado. Token inválido o expirado.' }),
        {
          status: 401,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Obtener datos del usuario
    const { data: userData, error: userError } = await supabaseClient
      .from('users')
      .select('id, role')
      .eq('auth_user_id', user.id)
      .single()

    if (userError || !userData) {
      return new Response(
        JSON.stringify({ error: 'Usuario no encontrado en la base de datos.' }),
        {
          status: 404,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Parsear body
    const { type, amount, note } = await req.json()

    // Validar datos
    if (!type || !amount) {
      return new Response(
        JSON.stringify({ error: 'Datos incompletos. Se requiere type y amount.' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Validar tipo de movimiento
    const tiposValidos = ['apertura', 'ingreso', 'salida', 'cierre']
    if (!tiposValidos.includes(type)) {
      return new Response(
        JSON.stringify({
          error: `Tipo de movimiento inválido. Debe ser uno de: ${tiposValidos.join(', ')}`,
        }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Validar monto
    if (amount < 0) {
      return new Response(
        JSON.stringify({ error: 'El monto debe ser mayor o igual a 0.' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Si es apertura, verificar que no haya otra apertura activa
    if (type === 'apertura') {
      const { data: aperturaActiva } = await supabaseClient
        .from('cash_sessions')
        .select('id')
        .eq('user_id', userData.id)
        .eq('status', 'open')
        .single()

      if (aperturaActiva) {
        return new Response(
          JSON.stringify({ error: 'Ya existe una caja abierta. Debe cerrarla antes de abrir otra.' }),
          {
            status: 400,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          }
        )
      }

      // Crear sesión de caja
      const { data: sessionData, error: sessionError } = await supabaseClient
        .from('cash_sessions')
        .insert({
          user_id: userData.id,
          opening_amount: amount,
          status: 'open',
          notes: note || 'Apertura de caja',
        })
        .select()
        .single()

      if (sessionError) {
        return new Response(
          JSON.stringify({ error: 'Error al crear sesión de caja: ' + sessionError.message }),
          {
            status: 500,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          }
        )
      }
    }

    // Registrar movimiento
    const { data: movimientoData, error: movimientoError } = await supabaseClient
      .from('cash_movements')
      .insert({
        user_id: userData.id,
        type: type,
        amount: amount,
        note: note || `Movimiento de tipo: ${type}`,
      })
      .select()
      .single()

    if (movimientoError) {
      console.error('Error al registrar movimiento:', movimientoError)
      return new Response(
        JSON.stringify({ error: 'Error al registrar movimiento: ' + movimientoError.message }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Calcular balance actual
    const { data: movimientos } = await supabaseClient
      .from('cash_movements')
      .select('type, amount')
      .eq('user_id', userData.id)
      .gte('created_at', new Date().toISOString().split('T')[0])

    const balance = movimientos?.reduce((acc, mov) => {
      if (mov.type === 'apertura' || mov.type === 'ingreso') {
        return acc + Number(mov.amount)
      } else if (mov.type === 'salida') {
        return acc - Number(mov.amount)
      }
      return acc
    }, 0) || 0

    // Respuesta exitosa
    return new Response(
      JSON.stringify({
        status: 'success',
        message: `Movimiento de ${type} registrado exitosamente`,
        data: {
          movimiento: movimientoData,
          balance_actual: balance,
        },
      }),
      {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  } catch (error) {
    console.error('Error general:', error)
    return new Response(
      JSON.stringify({ error: 'Error interno del servidor: ' + error.message }),
      {
        status: 500,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      }
    )
  }
})
