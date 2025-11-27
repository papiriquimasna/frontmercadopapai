import { createClient } from '@supabase/supabase-js'

const supabaseUrl = 'https://gmopsszcdhovffxixbjh.supabase.co'
const supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imdtb3Bzc3pjZGhvdmZmeGl4YmpoIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAxMTM5NjYsImV4cCI6MjA3NTY4OTk2Nn0.M0aSyV8Kem7kHjVJiVGjHnOcT1DdxXfotpDRxMNZbBQ'

export const supabase = createClient(supabaseUrl, supabaseAnonKey)
