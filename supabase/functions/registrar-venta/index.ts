// Edge Function: registrar-venta
// Método: POST
// Descripción: Registra una venta completa con sus detalles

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

    // Obtener datos del usuario desde la tabla users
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
    const { payment_method, tender_amount, items } = await req.json()

    // Validar datos
    if (!payment_method || !items || items.length === 0) {
      return new Response(
        JSON.stringify({ error: 'Datos incompletos. Se requiere payment_method e items.' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Validar apertura de caja
    const { data: aperturaData } = await supabaseClient.rpc('fn_validar_apertura_caja', {
      p_user_id: userData.id,
    })

    if (!aperturaData || !aperturaData[0]?.has_open_session) {
      return new Response(
        JSON.stringify({ error: 'No hay caja abierta. Debe abrir caja antes de registrar ventas.' }),
        {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Registrar venta usando la función SQL
    const { data: ventaData, error: ventaError } = await supabaseClient.rpc('fn_registrar_venta', {
      p_user_id: userData.id,
      p_payment_method: payment_method,
      p_tender_amount: tender_amount || null,
      p_items: items,
    })

    if (ventaError) {
      console.error('Error al registrar venta:', ventaError)
      return new Response(
        JSON.stringify({ error: 'Error al registrar venta: ' + ventaError.message }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Respuesta exitosa
    return new Response(
      JSON.stringify({
        status: 'success',
        message: 'Venta registrada exitosamente',
        data: ventaData[0],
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
