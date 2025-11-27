// Edge Function: obtener-dashboard-caja
// Método: GET
// Descripción: Obtiene el dashboard de caja del usuario autenticado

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
      .select('id, role, full_name, email')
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

    // Obtener dashboard usando la función SQL
    const { data: dashboardData, error: dashboardError } = await supabaseClient.rpc(
      'fn_obtener_dashboard_caja',
      {
        p_user_id: userData.id,
      }
    )

    if (dashboardError) {
      console.error('Error al obtener dashboard:', dashboardError)
      return new Response(
        JSON.stringify({ error: 'Error al obtener dashboard: ' + dashboardError.message }),
        {
          status: 500,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        }
      )
    }

    // Obtener ventas del día por método de pago
    const { data: ventasPorMetodo, error: ventasError } = await supabaseClient
      .from('sales_header')
      .select('payment_method, total')
      .eq('user_id', userData.id)
      .gte('created_at', new Date().toISOString().split('T')[0])

    const totalPorMetodo = ventasPorMetodo?.reduce((acc: any, venta: any) => {
      const metodo = venta.payment_method
      acc[metodo] = (acc[metodo] || 0) + Number(venta.total)
      return acc
    }, {})

    // Obtener movimientos de caja del día
    const { data: movimientos, error: movimientosError } = await supabaseClient
      .from('cash_movements')
      .select('*')
      .eq('user_id', userData.id)
      .gte('created_at', new Date().toISOString().split('T')[0])
      .order('created_at', { ascending: false })

    // Respuesta exitosa
    return new Response(
      JSON.stringify({
        status: 'success',
        data: {
          usuario: {
            id: userData.id,
            nombre: userData.full_name,
            email: userData.email,
            rol: userData.role,
          },
          resumen: dashboardData[0] || { total_vendido: 0, numero_ventas: 0 },
          total_por_metodo: totalPorMetodo || {},
          movimientos: movimientos || [],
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
