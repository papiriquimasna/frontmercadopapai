import { supabase } from './supabase'

const API_URL = 'http://127.0.0.1:8000/api'

// Helper para obtener el token
const getToken = () => localStorage.getItem('access_token')

// Helper para headers con autenticación
const getAuthHeaders = () => ({
  'Content-Type': 'application/json',
  'Authorization': `Bearer ${getToken()}`
})

// ============================================
// AUTENTICACIÓN
// ============================================

export const authAPI = {
  async login(email: string, password: string) {
    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password
    })
    
    if (error) {
      if (error.message.includes('Email not confirmed')) {
        throw new Error('Por favor confirma tu email antes de iniciar sesión. Revisa tu bandeja de entrada.')
      }
      throw error
    }
    
    // Guardar token y usuario
    if (data.session) {
      localStorage.setItem('access_token', data.session.access_token)
      localStorage.setItem('refresh_token', data.session.refresh_token)
      
      // Obtener datos del usuario desde la tabla users
      const { data: userData, error: userError } = await supabase
        .from('users')
        .select('*')
        .eq('auth_user_id', data.user.id)
        .single()
      
      if (userError) {
        console.error('Error al obtener usuario:', userError)
        throw new Error('Usuario no encontrado en la base de datos. Contacta al administrador.')
      }
      
      if (userData) {
        localStorage.setItem('user', JSON.stringify(userData))
      } else {
        throw new Error('Usuario no vinculado en la base de datos')
      }
    }
    
    return data
  },
  
  async register(email: string, password: string, fullName: string) {
    // Registrar en Supabase Auth con auto-confirmación
    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: {
          full_name: fullName
        },
        emailRedirectTo: window.location.origin,
        // Auto-confirmar email (solo funciona si está desactivado en Supabase)
      }
    })
    
    if (error) throw error
    
    // Si el usuario se creó, vincularlo con la tabla users
    if (data.user) {
      // Esperar un momento para que Auth procese
      await new Promise(resolve => setTimeout(resolve, 1000))
      
      // Insertar en tabla users con rol cajero por defecto
      const { error: insertError } = await supabase
        .from('users')
        .insert({
          auth_user_id: data.user.id,
          email: email,
          full_name: fullName,
          role: 'cajero',
          is_active: true
        })
      
      if (insertError) {
        console.error('Error al vincular usuario:', insertError)
      }
      
      // Si el email está confirmado automáticamente, hacer login
      if (data.session) {
        localStorage.setItem('access_token', data.session.access_token)
        localStorage.setItem('refresh_token', data.session.refresh_token)
        
        // Obtener datos del usuario
        const { data: userData } = await supabase
          .from('users')
          .select('*')
          .eq('auth_user_id', data.user.id)
          .single()
        
        if (userData) {
          localStorage.setItem('user', JSON.stringify(userData))
        }
      }
    }
    
    return data
  },
  
  async logout() {
    await supabase.auth.signOut()
    localStorage.removeItem('access_token')
    localStorage.removeItem('refresh_token')
    localStorage.removeItem('user')
  },
  
  getCurrentUser() {
    const userStr = localStorage.getItem('user')
    return userStr ? JSON.parse(userStr) : null
  }
}

// ============================================
// PRODUCTOS
// ============================================

export const productsAPI = {
  async getAll() {
    const { data, error } = await supabase
      .from('products')
      .select(`
        *,
        category:categories(*)
      `)
      .eq('is_active', true)
      .order('name')
    
    if (error) throw error
    return data
  },
  
  async getByCategory(categoryId: number) {
    const { data, error } = await supabase
      .from('products')
      .select('*')
      .eq('category_id', categoryId)
      .eq('is_active', true)
    
    if (error) throw error
    return data
  }
}

// ============================================
// CATEGORÍAS
// ============================================

export const categoriesAPI = {
  async getAll() {
    const { data, error } = await supabase
      .from('categories')
      .select('*')
      .eq('is_active', true)
      .order('name')
    
    if (error) throw error
    return data
  }
}

// ============================================
// VENTAS
// ============================================

export const salesAPI = {
  async registrarVenta(venta: {
    payment_method: string
    tender_amount?: number
    items: Array<{
      product_id: number
      quantity: number
      unit_price: number
      subtotal: number
    }>
  }) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    // Llamar a la función SQL
    const { data, error } = await supabase.rpc('fn_registrar_venta', {
      p_user_id: user.id,
      p_payment_method: venta.payment_method,
      p_tender_amount: venta.tender_amount || null,
      p_items: venta.items
    })
    
    if (error) throw error
    return data
  },
  
  async getMisVentas() {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('sales_header')
      .select(`
        *,
        details:sales_detail(*)
      `)
      .eq('user_id', user.id)
      .order('created_at', { ascending: false })
    
    if (error) throw error
    return data
  }
}

// ============================================
// PEDIDOS (ORDERS)
// ============================================

export const ordersAPI = {
  async crearPedido(pedido: {
    delivery_address?: string
    notes?: string
    payment_method: string
    items: Array<{
      product_id: number
      quantity: number
      unit_price: number
      subtotal: number
    }>
  }) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase.rpc('fn_crear_pedido', {
      p_customer_id: user.id,
      p_payment_method: pedido.payment_method,
      p_delivery_address: pedido.delivery_address || null,
      p_notes: pedido.notes || null,
      p_items: pedido.items
    })
    
    if (error) throw error
    return data
  },
  
  async getMisPedidos() {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('orders')
      .select(`
        *,
        details:order_details(
          *,
          product:products(*)
        )
      `)
      .eq('customer_id', user.id)
      .order('created_at', { ascending: false })
    
    if (error) throw error
    return data
  },
  
  async getPedidosPendientes() {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    // Solo cajeros y admin pueden ver todos los pedidos pendientes
    if (user.role !== 'cajero' && user.role !== 'admin') {
      throw new Error('No autorizado')
    }
    
    const { data, error } = await supabase
      .from('orders')
      .select(`
        *,
        customer:users!orders_customer_id_fkey(full_name, email, phone),
        details:order_details(
          *,
          product:products(*)
        )
      `)
      .in('status', ['pending', 'confirmed', 'preparing', 'ready'])
      .order('created_at', { ascending: true })
    
    if (error) throw error
    return data
  },
  
  async confirmarPedido(orderId: number) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase.rpc('fn_confirmar_pedido', {
      p_order_id: orderId,
      p_cashier_id: user.id
    })
    
    if (error) throw error
    return data
  },
  
  async completarPedido(orderId: number) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase.rpc('fn_completar_pedido', {
      p_order_id: orderId,
      p_cashier_id: user.id
    })
    
    if (error) throw error
    return data
  },
  
  async cancelarPedido(orderId: number, reason: string) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase.rpc('fn_cancelar_pedido', {
      p_order_id: orderId,
      p_user_id: user.id,
      p_reason: reason
    })
    
    if (error) throw error
    return data
  },
  
  async cambiarEstado(orderId: number, newStatus: string) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('orders')
      .update({ status: newStatus, updated_at: new Date().toISOString() })
      .eq('id', orderId)
      .select()
      .single()
    
    if (error) throw error
    return data
  }
}

// ============================================
// SALDO (BALANCE)
// ============================================

export const balanceAPI = {
  async getMiSaldo() {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('users')
      .select('balance')
      .eq('id', user.id)
      .single()
    
    if (error) throw error
    return data.balance
  },
  
  async getMisTransacciones() {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('balance_transactions')
      .select('*')
      .eq('user_id', user.id)
      .order('created_at', { ascending: false })
      .limit(50)
    
    if (error) throw error
    return data
  },
  
  async agregarSaldo(amount: number) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase.rpc('fn_agregar_saldo', {
      p_user_id: user.id,
      p_amount: amount,
      p_type: 'deposit'
    })
    
    if (error) throw error
    return data
  }
}

// ============================================
// CAJA
// ============================================

export const cajaAPI = {
  async validarApertura() {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('cash_sessions')
      .select('*')
      .eq('user_id', user.id)
      .eq('status', 'open')
      .order('opened_at', { ascending: false })
      .limit(1)
      .single()
    
    return { has_open_session: !!data, session: data }
  },
  
  async abrirCaja(opening_amount: number, note?: string) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    const { data, error } = await supabase
      .from('cash_sessions')
      .insert({
        user_id: user.id,
        opening_amount,
        status: 'open',
        notes: note
      })
      .select()
      .single()
    
    if (error) throw error
    
    // Registrar movimiento
    await supabase.from('cash_movements').insert({
      user_id: user.id,
      type: 'apertura',
      amount: opening_amount,
      note: note || 'Apertura de caja'
    })
    
    return data
  },
  
  async cerrarCaja(closing_amount: number, note?: string) {
    const user = authAPI.getCurrentUser()
    if (!user) throw new Error('Usuario no autenticado')
    
    // Obtener sesión abierta
    const { session } = await this.validarApertura()
    if (!session) throw new Error('No hay caja abierta')
    
    // Calcular totales
    const { data: movements } = await supabase
      .from('cash_movements')
      .select('type, amount')
      .eq('user_id', user.id)
      .gte('created_at', session.opened_at)
    
    const ingresos = movements
      ?.filter(m => m.type === 'ingreso' || m.type === 'apertura')
      .reduce((sum, m) => sum + Number(m.amount), 0) || 0
    
    const salidas = movements
      ?.filter(m => m.type === 'salida')
      .reduce((sum, m) => sum + Number(m.amount), 0) || 0
    
    const expected_amount = ingresos - salidas
    const difference = closing_amount - expected_amount
    
    // Actualizar sesión
    const { data, error } = await supabase
      .from('cash_sessions')
      .update({
        closing_amount,
        expected_amount,
        difference,
        status: 'closed',
        closed_at: new Date().toISOString()
      })
      .eq('id', session.id)
      .select()
      .single()
    
    if (error) throw error
    
    // Registrar movimiento de cierre
    await supabase.from('cash_movements').insert({
      user_id: user.id,
      type: 'cierre',
      amount: closing_amount,
      note: note || 'Cierre de caja'
    })
    
    return { ...data, expected_amount, difference }
  }
}
