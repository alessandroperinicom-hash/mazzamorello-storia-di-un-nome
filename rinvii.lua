--[[
rinvii.lua — filtro Lua del volume *Mazzamorello* (decisioni Q7 a e F4).

Alla conversione, senza toccare i file di testo:
  1. le sigle diventano collegamenti:
       1 [M 5]            → il commento 1 [M 5]
       1 [Z 1] b          → il commento 1 [Z 1] b
       1 [C 6] c, 1 [M 1]* l → la voce dell'accenno negli Accenni
       1 [M 1]** a        → la scheda nel commento (le sottonote non hanno voce negli Accenni)
       1 [M 1]*, 1 [M 1]**, 1 [C 13]*, 1 [M 1] g* → la sottonota o l'excursus;
  2. i rinvii ai paragrafi diventano collegamenti all'ancora del paragrafo:
       «1 [M 5], § 22», «1 [Z 1], §§ 29-30», «1 [C 13]*, § 5», «1 [M 1] g*, § 4.1»,
       «§ 12» nel commento stesso, «Excursus, § 8»,
       «(Appendice ai commenti), 1 [Z 1], Livello 3»;
  3. mette gli spazi indivisibili nelle sigle e dopo § (anche nei titoli, dove non fa collegamenti).

Un rinvio il cui paragrafo non esiste resta testo semplice e va nel registro
_rinvii/<capitolo>.tsv, che si rilegge dopo la compilazione.
]]

local NBSP = "\u{00A0}"
local M = "\1"            -- segnaposto interno: "\1 " sta per uno spazio indivisibile già presente

------------------------------------------------------------------------
-- Indice delle ancore e delle sigle, letto dai file .md del progetto
------------------------------------------------------------------------

local file_of = {}        -- ancora → nome del file senza estensione
local sigla_to_id = {}    -- chiave di sigla → ancora
local appc_of = {}        -- chiave di sigla → prefisso delle ancore nell'Appendice ai commenti
local chapter_ids = {}    -- ancore dei titoli di commento (z1, m5, sag1 …)
local h1_of_file = {}     -- file del commento → ancora del suo titolo

local function project_dir()
  if quarto and quarto.project and quarto.project.directory then
    return quarto.project.directory
  end
  return pandoc.system.get_working_directory()
end

local function read_file(path)
  local fh = io.open(path, "r")
  if not fh then return nil end
  local s = fh:read("a")
  fh:close()
  return s
end

local function list_md(dir)
  local out = {}
  for _, name in ipairs(pandoc.system.list_directory(dir)) do
    -- i testi del volume e la pagina d'apertura; non LEGGIMI.md né la relazione
    if name:match("^1_.*%.md$") or name == "index.md" then table.insert(out, name) end
  end
  table.sort(out)
  return out
end

-- i file dei commenti: 1_Z1.md, 1_M5.md, 1_C13.md, 1_Sag1.md …
local function is_commento(name)
  return name:match("^1_[ZMC]%d+b?%.md$") or name:match("^1_Sag%d+%.md$")
end
local function is_accenni(name) return name:match("_accenni%.md$") end
local function is_appc(name) return name:match("_appendice_commenti%.md$") end

------------------------------------------------------------------------
-- Lettura di una sigla in un testo normalizzato (spazi " " o "\1 ")
------------------------------------------------------------------------

local SERIES = { Z = "Z", M = "M", C = "C", ["Sag."] = "Sag" }
local WORDLIKE = { a = true, e = true, i = true }  -- lettere che sono anche parole italiane

-- salta uno spazio (normale o indivisibile); restituisce la nuova posizione o nil
local function skip_space(t, p)
  if t:sub(p, p) == " " then return p + 1 end
  if t:sub(p, p + 1) == M .. " " then return p + 2 end
  return nil
end

-- la lettera alla posizione p è una lettera di sigla? restituisce lettera, posizione dopo
local function read_letter(t, p)
  local q = skip_space(t, p)
  if not q then return nil end
  local l = t:sub(q, q)
  if not l:match("^[a-n]$") then return nil end
  local r = q + 1
  local nxt = t:sub(r, r)
  -- a-bis, a-i (intervallo)
  if t:sub(r, r + 3) == "-bis" then
    return l .. "-bis", r + 4
  end
  if nxt == "-" and t:sub(r + 1, r + 1):match("^[a-n]$") then
    local after = t:sub(r + 2, r + 2)
    if after == "" or after:match("^[%s%p\1]") then
      return l .. "-" .. t:sub(r + 1, r + 1), r + 2, true
    end
  end
  if nxt == "" or nxt == "*" or nxt:match("^[,;:%.%)%]%?!]") or nxt == "\194" then
    return l, r
  end
  local s2 = skip_space(t, r)
  if s2 then
    -- dopo uno spazio: «a», «e», «i» sono lettere solo davanti a un trattino lungo
    if WORDLIKE[l] then
      if t:sub(s2, s2 + 2) == "—" then return l, r end
      return nil
    end
    return l, r
  end
  return nil
end

-- legge una sigla che comincia alla posizione p; restituisce un oggetto sigla o nil
local function read_sigla(t, p)
  local d, e1 = t:match("^(%d)()", p)
  if not d then return nil end
  local q = skip_space(t, e1)
  if not q or t:sub(q, q) ~= "[" then return nil end
  local ser, e2 = t:match("^(%u%a*%.?)()", q + 1)
  if not ser or not SERIES[ser] then return nil end
  local q2 = skip_space(t, e2)
  if not q2 then return nil end
  local num, e3 = t:match("^(%d+)%]()", q2)
  if not num then return nil end
  local s = { tipo = d, series = SERIES[ser], num = num, start = p }
  local pos = e3
  local st1 = t:match("^(%*+)", pos)
  if st1 then s.st1 = st1; pos = pos + #st1 end
  local l1, after1, range1 = read_letter(t, pos)
  if l1 then
    s.l1 = l1; s.range = range1; pos = after1
    local st2 = t:match("^(%*+)", pos)
    if st2 then
      s.st2 = st2; pos = pos + #st2
    elseif not range1 and not l1:match("%-") then
      local l2, after2, range2 = read_letter(t, pos)
      if l2 and not range2 then s.l2 = l2; pos = after2 end
    end
  end
  s.stop = pos   -- prima posizione dopo la sigla
  return s
end

local function key_of(s, upto)
  local base = s.series .. s.num
  if upto == "base" then return base end
  local k = base .. (s.st1 or "")
  if upto == "st1" then return k end
  k = k .. (s.l1 or "") .. (s.st2 or "")
  if upto == "l1" then return k end
  return k .. (s.l2 or "")
end

------------------------------------------------------------------------
-- Costruzione dell'indice
------------------------------------------------------------------------

local function heading_lines(text)
  local out = {}
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do
    if line:match("^#+ ") then
      local id = line:match("{#([%w%-]+)")
      local level = #line:match("^(#+)")
      local body = line:gsub("^#+ ", ""):gsub("%s*{[^}]*}%s*$", ""):gsub("\\(.)", "%1")
      table.insert(out, { id = id, level = level, text = body })
    end
  end
  return out
end

local function first_sigla_in(text)
  local p = 1
  while true do
    local q = text:find("%d[ " .. M .. "]", p)
    if not q then return nil end
    local s = read_sigla(text, q)
    if s then return s end
    p = q + 1
  end
end

local function build_index()
  local dir = project_dir()
  local names = list_md(dir)
  local texts = {}
  for _, n in ipairs(names) do
    local t = read_file(pandoc.path.join({ dir, n })) or ""
    texts[n] = t
    local stem = n:gsub("%.md$", "")
    for id in t:gmatch("{#([%w%-]+)") do
      if not file_of[id] then file_of[id] = stem end
    end
  end
  local function add(key, id)
    if key and id and not sigla_to_id[key] then sigla_to_id[key] = id end
  end
  -- 1. i titoli dei commenti: la sigla nuda porta al commento
  for _, n in ipairs(names) do
    if is_commento(n) then
      for _, h in ipairs(heading_lines(texts[n])) do
        if h.level == 1 and h.id then
          local s = first_sigla_in(h.text)
          if s then
            add(key_of(s), h.id)
            chapter_ids[h.id] = true
            h1_of_file[n:gsub("%.md$", "")] = h.id
          end
        end
      end
    end
  end
  -- 2. le voci degli Accenni: la sigla con lettera porta all'accenno
  for _, n in ipairs(names) do
    if is_accenni(n) then
      for _, h in ipairs(heading_lines(texts[n])) do
        if h.level >= 2 and h.id then
          local s = first_sigla_in(h.text)
          if s then add(key_of(s), h.id) end
        end
      end
    end
  end
  -- 3. gli altri titoli dei commenti: sottonote, excursus, schede di 1 [M 1]**
  for _, n in ipairs(names) do
    if is_commento(n) then
      for _, h in ipairs(heading_lines(texts[n])) do
        if h.level >= 2 and h.id then
          local s = first_sigla_in(h.text)
          if s then add(key_of(s), h.id) end
        end
      end
    end
  end
  -- 4. le voci dell'Appendice ai commenti: per «Livello N» e per i § senza sigla
  for _, n in ipairs(names) do
    if is_appc(n) then
      for _, h in ipairs(heading_lines(texts[n])) do
        if h.level == 2 and h.id then
          local s = first_sigla_in(h.text)
          local pre = h.id:match("^(appc%-[%w]+)%-")
          if s and pre then appc_of[key_of(s)] = pre end
        end
      end
    end
  end
end

------------------------------------------------------------------------
-- Risoluzione
------------------------------------------------------------------------

local function lookup(s)
  for _, upto in ipairs({ "all", "l1", "st1", "base" }) do
    local k = key_of(s, upto)
    if sigla_to_id[k] then return sigla_to_id[k] end
  end
  return nil
end

-- capitolo (ancora del titolo) e ambito di numerazione ("sec" o "excursus") di una sigla
local function scope_of(s)
  local ch
  if s.series == "Z" and s.num == "1" and s.l1 == "b" and not s.st1 then
    ch = sigla_to_id["Z1b"]
  else
    ch = sigla_to_id[key_of(s, "base")]
  end
  if not ch then return nil end
  if s.st2 then return ch, "excursus" end
  if s.st1 then
    local id = sigla_to_id[key_of(s, "st1")]
    if id and id:match("excursus") then return ch, "excursus" end
  end
  return ch, "sec"
end

local function para_anchor(ch, scope, num)
  return ch .. "-" .. scope .. "-" .. num:gsub("%.", "-")
end

local IS_EPUB = false
local function href(id)
  if IS_EPUB then return "#" .. id end
  local stem = file_of[id]
  return stem .. ".html#" .. id
end

------------------------------------------------------------------------
-- Registro
------------------------------------------------------------------------

local LOG = {}
local CUR_FILE = "volume"
local function log(kind, where, text, target, status)
  table.insert(LOG, table.concat({ kind, where or "-", (text:gsub("\1 ", " ")), target or "-", status }, "\t"))
end

------------------------------------------------------------------------
-- Elaborazione del testo
------------------------------------------------------------------------

-- testo normalizzato di una sequenza di Str/Space/SoftBreak
local function norm(s) return (s:gsub(NBSP, M .. " ")) end
local function denorm(s) return (s:gsub(M .. " ", NBSP)) end

-- converte un tratto di testo normalizzato in Str e Space
local function text_inlines(t)
  local out = pandoc.Inlines({})
  t = denorm(t)
  local first = true
  for piece in (t .. " "):gmatch("([^ ]*) ") do
    if not first then out:insert(pandoc.Space()) end
    if piece ~= "" then out:insert(pandoc.Str(piece)) end
    first = false
  end
  return out
end

-- spazi indivisibili in una sigla o in un rinvio
local function nb(t) return (denorm(t):gsub(" ", NBSP)) end

-- numero di paragrafo alla posizione p: 12, 26.4, 29-bis, 29-bis.2, 10-ter
local function read_num(t, p)
  local n, e = t:match("^(%d+)()", p)
  if not n then return nil end
  local suf = t:match("^%-bis", e) or t:match("^%-ter", e)
  if suf then n = n .. suf; e = e + #suf end
  while true do
    local d, e2 = t:match("^%.(%d+)()", e)
    if not d then break end
    n = n .. "." .. d; e = e2
  end
  return n, e
end

-- legge «§ 12», «§§ 12-22», «§§ 5 e 9», «§§ 42, 44, 48»: elenco di {num, a, b} e posizione finale
local function read_par_list(t, p)
  local sym_end = p + #"§"
  if t:sub(sym_end, sym_end + #"§" - 1) == "§" then sym_end = sym_end + #"§" end
  local q = skip_space(t, sym_end)
  if not q then return nil end
  local items = {}
  local n, e = read_num(t, q)
  if not n then return nil end
  table.insert(items, { num = n, a = p, b = e })   -- il primo collegamento comprende «§ »
  local pos = e
  while true do
    local nxt
    if t:sub(pos, pos) == "-" and t:sub(pos + 1, pos + 1):match("%d") then
      nxt = pos + 1
    else
      local c = t:match("^, ()%d", pos) or t:match("^ e ()%d", pos)
      if c then nxt = c end
    end
    if not nxt then break end
    local n2, e2 = read_num(t, nxt)
    if not n2 then break end
    -- «§ 5, 1 [M 1]»: la cifra è l'inizio di una sigla, non un paragrafo
    if t:sub(e2, e2 + 1) == " [" or t:sub(e2, e2 + 2) == M .. " [" then break end
    table.insert(items, { num = n2, a = nxt, b = e2 })
    pos = e2
  end
  return items, pos
end

local process_blocks -- dichiarazione anticipata

-- Eccezioni lette sul testo: rinvii senza sigla che il contesto attribuisce a un altro commento
-- e che nessuna regola generale riconosce. Chiave: ancora del paragrafo in cui il rinvio si trova
-- e un tratto del capoverso; valore: il commento cui il rinvio appartiene.
local ECCEZIONI = {
  -- 1 [Sag. 1], Nota ai criteri: «Lo studio rimanda in particolare a 1 [C 6], che ne riprende
  -- i risultati nel commento al § 3: per la parola folletto (§ 1.2) … (§§ 7.1-7.4).»
  { where = "sag1-nota-criteri", contains = "rimanda in particolare a 1", ch = "c6" },
  -- 1 [Z 1] b, § 17: «l’ipotesi D di 1 [Z 1], § 42 — sarebbe caduta, e con essa una parte
  -- dell’argomento del § 43» (1 [Z 1] b non ha § 43)
  { where = "z1b-sec-17", ends = "argomento del ", ch = "z1" },
  -- 1 [Z 1] b, § 20: «ricostruita in 1 [Z 1], dove è discussa come ipotesi J al § 42»
  { where = "z1b-sec-20", ends = "come ipotesi J al ", ch = "z1" },
  -- 1 [M 5], § 36: «(1 [C 13], Premessa e §§ 5-6; l’analisi mazzar + morro vi è respinta, § 5)»
  { where = "m5-sec-36", ends = "vi è respinta, ", ch = "c13" },
  -- Fonti e bibliografia: «Attraverso Tešić 2013 (1 [M 1] g*, § 8.1) e Lozica 1995 (§ 8.2)»
  { where = "bibl-attraverso", ends = "Lozica 1995 (", ch = "m1", scope = "excursus" },
  -- Il sistema delle sigle: «subito dopo 1 [C 6], il cui § 3 ne riprende i risultati»
  { where = "sigle", file = "1_apparati_sigle", ends = "il cui ", ch = "c6" },
}

local function eccezione(where, ptext, before)
  local sec = where:match("#(.*)$") or ""
  local file = where:match("^([^#]*)") or ""
  local b = before:gsub(M, "")
  for _, e in ipairs(ECCEZIONI) do
    local place = (e.where and sec == e.where) or (e.file and file == e.file)
    local text = (e.contains and ptext:gsub(M, ""):find(e.contains, 1, true))
      or (e.ends and b:sub(-#e.ends) == e.ends)
    if place and text then return e.ch, e.scope or "sec" end
  end
  return nil
end

-- citazione di un'opera esterna con il suo paragrafo: «Buck 1949, § 17.22», «Buck, § 17.22»
local function citazione_esterna(before)
  local b = before:gsub(M, " ")
  return b:match("%u[%a’']+ %d%d%d%d%a?,%s*$") or b:match("Buck,%s*$")
end

local ALLOWED = { [","] = true, ["e"] = true, ["al"] = true, ["ai"] = true, ["nota"] = true,
  ["note"] = true, ["la"] = true, ["le"] = true, ["nella"] = true, ["nelle"] = true,
  ["<T>"] = true, ["("] = true, ["Premessa"] = true, ["Premessa;"] = true }

-- fra la sigla e il § ci sono solo virgole, parentesi e parole di raccordo?
local function gap_ok(gap)
  local g = gap:gsub(M, " "):gsub(",", " , "):gsub("%(", " ( ")
  for tok in g:gmatch("%S+") do
    if not ALLOWED[tok] then return false end
  end
  return true
end

-- st: { ch = ancora del commento corrente, exc = dentro un excursus,
--       nolink = solo spazi indivisibili, where = luogo per il registro, ps = stato del capoverso }
-- ps: { pending = sigla cui può legarsi il § che segue, gap = testo dopo di essa,
--       ptext = testo del capoverso fin qui, clause = sigla della proposizione in corso,
--       depth = profondità delle parentesi }
local function new_ps() return { gap = "", ptext = "", depth = 0 } end

local function process_inlines(inls, st)
  local out = pandoc.Inlines({})
  local ps = st.ps
  if not ps then ps = new_ps(); st = setmetatable({ ps = ps }, { __index = st }) end

  -- aggiorna la proposizione con un carattere di testo comune
  local function scan_char(t, p)
    local c = t:sub(p, p)
    if c == "(" then
      ps.depth = ps.depth + 1
    elseif c == ")" then
      ps.depth = ps.depth - 1
      if ps.clause and ps.depth < ps.clause.depth then ps.clause = nil end
    elseif c == ";" or c == ":" then
      if not t:sub(math.max(1, p - 8), p - 1):match("Premessa$") then ps.clause = nil end
    elseif c == "." then
      local n = t:sub(p + 1, p + 1)
      if n == "" or n == " " then ps.clause = nil end
    end
  end

  local function flush_run(run)
    if #run == 0 then return end
    local parts = {}
    for _, el in ipairs(run) do
      if el.t == "Str" then table.insert(parts, norm(el.text)) else table.insert(parts, " ") end
    end
    local t = table.concat(parts)
    local reps = {}
    local p = 1
    local last = 1
    while p <= #t do
      local c = t:sub(p, p)
      local handled = false
      if c:match("%d") and (p == 1 or not t:sub(p - 1, p - 1):match("[%w%.%-]")) then
        local s = read_sigla(t, p)
        if s then
          ps.gap = ps.gap .. t:sub(last, p - 1)
          local stxt = t:sub(s.start, s.stop - 1)
          local id = lookup(s)
          if s.series == "Z" and s.num == "1" and s.l1 == "b" and not s.st1 then
            id = sigla_to_id["Z1b"]
          end
          local inl
          if st.nolink or not id or (chapter_ids[id] and id == st.ch and not s.l1 and not s.st1) then
            inl = pandoc.Inlines({ pandoc.Str(nb(stxt)) })
            if not st.nolink and not id then log("sigla", st.where, stxt, "-", "SENZA-ANCORA") end
          else
            inl = pandoc.Inlines({ pandoc.Link({ pandoc.Str(nb(stxt)) }, href(id)) })
            log("sigla", st.where, stxt, id, "ok")
          end
          table.insert(reps, { a = s.start, b = s.stop, inl = inl })
          ps.pending = s; ps.gap = ""
          ps.clause = { s = s, depth = ps.depth, had_par = false }
          p = s.stop; last = p
          -- «, Livello N» dopo la sigla (Appendice ai commenti)
          local lv_a, lv_n, lv_b = t:match("^, ()Livello[ \1]+(%d)()", p)
          if lv_a then
            local pre = appc_of[key_of(s, "l1")] or appc_of[key_of(s, "st1")] or appc_of[key_of(s, "base")]
            local target = pre and (pre .. "-livello-" .. lv_n)
            local ltxt = t:sub(lv_a, lv_b - 1)
            if not st.nolink and target and file_of[target] then
              table.insert(reps, { a = lv_a, b = lv_b, inl = pandoc.Inlines({ pandoc.Link({ pandoc.Str(nb(ltxt)) }, href(target)) }) })
              log("livello", st.where, stxt .. ", " .. ltxt, target, "ok")
            elseif not st.nolink then
              log("livello", st.where, stxt .. ", " .. ltxt, target, "SENZA-ANCORA")
            end
            p = lv_b; last = p; ps.pending = nil; ps.clause.had_par = true
          end
          handled = true
        end
      elseif t:sub(p, p + #"§" - 1) == "§" then
        local items, stop = read_par_list(t, p)
        if items then
          local before = ps.gap .. t:sub(last, p - 1)
          local whole = ps.ptext .. t:sub(1, p - 1)
          local ch, scope, how
          if citazione_esterna(before) then
            how = "esterno"
          end
          -- 1. la sigla che precede, se in mezzo ci sono solo virgole, parentesi e parole di raccordo
          if not how and ps.pending and gap_ok(before) then
            ch, scope = scope_of(ps.pending); how = "sigla"
            if ps.clause and ps.clause.s == ps.pending then ps.clause.had_par = true end
          end
          -- 1 bis. «1 [C 6], Excursus, § 5»
          if not how and ps.pending and before:match("^,?[ \1]*Excursus,[ \1]*$") then
            ch = scope_of(ps.pending); scope = "excursus"; how = "sigla-excursus"
          end
          -- 2. «§ 43 di 1 [Z 1]»: la sigla che segue
          if not how then
            local q = t:match("^[ \1]+di[ \1]+()", stop) or t:match("^ del ()", stop)
            if q then
              local s2 = read_sigla(t, q)
              if s2 then ch, scope = scope_of(s2); how = "sigla-dopo" end
            end
          end
          -- 3. eccezioni lette sul testo
          if not how then
            local e, esc = eccezione(st.where, whole, before)
            if e then ch, scope, how = e, esc, "eccezione" end
          end
          -- 4. «a 1 [M 1], che raccoglie … (§ 5)»: il § fra parentesi nella proposizione
          --    della sigla, se la sigla non ha già i suoi §
          if not how and ps.clause and not ps.clause.had_par and before:match("%($") then
            ch, scope = scope_of(ps.clause.s); how = "clausola"
          end
          -- 5. senza sigla: il commento corrente
          if not how then
            local exc_prefix = before:match("[Ee]xcursus,?[ \1]*$")
            if st.ch then
              ch = st.ch
              if exc_prefix then scope = "excursus"; how = "excursus"
              elseif st.exc then scope = "excursus"; how = "nudo-excursus"
              else scope = "sec"; how = "nudo" end
            end
          end
          for _, it in ipairs(items) do
            local txt = t:sub(it.a, it.b - 1)
            local target
            if ch then
              target = para_anchor(ch, scope, it.num)
              if not file_of[target] and how == "nudo-excursus" then
                -- nell'excursus un § che l'excursus non ha rinvia al commento (per titolo di nota)
                local alt = para_anchor(ch, "sec", it.num)
                if file_of[alt] then target = alt end
              end
            end
            if st.nolink or how == "esterno" then
              table.insert(reps, { a = it.a, b = it.b, inl = pandoc.Inlines({ pandoc.Str(nb(txt)) }) })
              if how == "esterno" and not st.nolink then log("par-esterno", st.where, txt .. "  ‹" .. before:sub(-30):gsub("\1", "") .. "›", "-", "non collegato") end
            elseif target and file_of[target] then
              table.insert(reps, { a = it.a, b = it.b, inl = pandoc.Inlines({ pandoc.Link({ pandoc.Str(nb(txt)) }, href(target)) }) })
              local ctx = ""
              if how == "nudo" or how == "nudo-excursus" or how == "clausola" or how == "eccezione" then
                -- per la rilettura: c'è nel capoverso la sigla di un altro testo?
                local other = false
                local q = 1
                while true do
                  local f = whole:find("%d[ \1]%[", q)
                  if not f then break end
                  local s3 = read_sigla(whole, f)
                  if s3 then
                    local c3 = scope_of(s3)
                    if c3 and c3 ~= st.ch then other = true end
                  end
                  q = f + 1
                end
                if other or how == "clausola" or how == "eccezione" then
                  ctx = "  ‹" .. whole:sub(-170):gsub("\1", "") .. "›"
                end
              end
              log("par-" .. how, st.where, txt .. ctx, target, "ok")
            else
              table.insert(reps, { a = it.a, b = it.b, inl = pandoc.Inlines({ pandoc.Str(nb(txt)) }) })
              log("par-" .. (how or "?"), st.where, txt .. "  ‹" .. before:sub(-40):gsub("\1", "") .. "›", target, ch and "SENZA-ANCORA" or "SENZA-AMBITO")
            end
          end
          ps.gap = ""
          p = stop; last = p
          handled = true
        end
      end
      if not handled then scan_char(t, p); p = p + 1 end
    end
    ps.gap = ps.gap .. t:sub(last)
    ps.ptext = ps.ptext .. t
    if #reps == 0 then
      for _, el in ipairs(run) do out:insert(el) end
      return
    end
    table.sort(reps, function(x, y) return x.a < y.a end)
    local cur = 1
    for _, r in ipairs(reps) do
      if r.a > cur then out:extend(text_inlines(t:sub(cur, r.a - 1))) end
      out:extend(r.inl)
      cur = r.b
    end
    if cur <= #t then out:extend(text_inlines(t:sub(cur))) end
  end

  local run = {}
  for _, el in ipairs(inls) do
    if el.t == "Str" or el.t == "Space" or el.t == "SoftBreak" then
      table.insert(run, el)
    else
      flush_run(run); run = {}
      if el.t == "Emph" or el.t == "Strong" or el.t == "Underline" or el.t == "SmallCaps"
        or el.t == "Strikeout" or el.t == "Superscript" or el.t == "Subscript"
        or el.t == "Quoted" or el.t == "Span" then
        local saved_gap = ps.gap
        el.content = process_inlines(el.content, st)
        ps.gap = saved_gap .. ((el.t == "Emph" or el.t == "Quoted") and " <T> " or " <X> ")
      elseif el.t == "Note" then
        el.content = process_blocks(el.content, { ch = st.ch, exc = st.exc, where = st.where })
      elseif el.t == "LineBreak" then
        ps.gap = ps.gap .. " "
      else
        ps.gap = ps.gap .. " <X> "   -- collegamenti, codice e altro: interrompono il legame sigla-§
      end
      out:insert(el)
    end
  end
  flush_run(run)
  return out
end

-- stato di lettura: aggiornato dai titoli, nell'ordine del documento
local STATE = { ch = nil, exc = false }

local function update_state(h)
  local id = h.identifier or ""
  if id ~= "" then STATE.last = id end
  if h.level == 1 then
    STATE.ch = chapter_ids[id] and id or nil
    STATE.exc = false
  elseif h.level == 2 then
    local appc = id:match("^appc%-")
    if appc then
      -- Appendice ai commenti: i § senza sigla rinviano al commento della voce
      local pre = id:match("^(appc%-[%w]+)")
      STATE.ch, STATE.exc = nil, false
      for key, p in pairs(appc_of) do
        if p == pre then
          local base_id = sigla_to_id[key:match("^(%a+%d+b?)")] or sigla_to_id[key]
          if key:match("^Z1b") then base_id = sigla_to_id["Z1b"] end
          STATE.ch = base_id
          STATE.exc = (key:find("%*") ~= nil) and (key ~= "M1*" and key ~= "M1**")
        end
      end
    elseif STATE.ch then
      STATE.exc = id:match("%-excursus$") ~= nil
    end
  end
end

process_blocks = function(blocks, inherited)
  local out = pandoc.Blocks({})
  for _, b in ipairs(blocks) do
    local st
    if inherited then
      st = { ch = inherited.ch, exc = inherited.exc, where = inherited.where }
    else
      st = { ch = STATE.ch, exc = STATE.exc, where = CUR_FILE .. "#" .. (STATE.last or "") }
    end
    if b.t == "Header" then
      update_state(b)
      b.content = process_inlines(b.content, { nolink = true, ch = STATE.ch, where = st.where })
    elseif b.t == "Para" or b.t == "Plain" then
      b.content = process_inlines(b.content, st)
    elseif b.t == "LineBlock" then
      for i, line in ipairs(b.content) do b.content[i] = process_inlines(line, st) end
    elseif b.t == "Div" and (b.identifier:match("^quarto%-") or b.classes:includes("hidden")) then
      -- materiali nascosti che Quarto mette nella pagina (barra laterale, titoli, metadati):
      -- non si toccano, perché da lì Quarto compone l'indice laterale e la navigazione
    elseif b.t == "BlockQuote" or b.t == "Div" then
      b.content = process_blocks(b.content, inherited and st or nil)
    elseif b.t == "BulletList" or b.t == "OrderedList" then
      for i, item in ipairs(b.content) do b.content[i] = process_blocks(item, st) end
    elseif b.t == "DefinitionList" then
      for i, item in ipairs(b.content) do
        item[1] = process_inlines(item[1], st)
        for j, def in ipairs(item[2]) do item[2][j] = process_blocks(def, st) end
      end
    elseif b.t == "Table" then
      b = b:walk({
        Plain = function(pl) pl.content = process_inlines(pl.content, st); return pl end,
        Para = function(pa) pa.content = process_inlines(pa.content, st); return pa end,
      })
    end
    out:insert(b)
  end
  return out
end

------------------------------------------------------------------------
-- ePub: le pagine di parte
------------------------------------------------------------------------
-- Nel sito ogni file di parte (1_Z_commenti.md, 1_M_commenti.md, 1_C_commenti.md, 1_apparati.md)
-- è una pagina. Nell'ePub Quarto ne tiene il solo titolo nell'indice e ne perde il testo
-- (le Note ai criteri della sezione): qui il file è reinserito per intero, prima del primo
-- capitolo della sua parte, come nell'ordine di _quarto.yml.
local function part_files()
  local yml = read_file(pandoc.path.join({ project_dir(), "_quarto.yml" })) or ""
  local map, pending = {}, nil
  for line in (yml .. "\n"):gmatch("([^\n]*)\n") do
    local pf = line:match("^%s*%- part:%s*([%w_%.%-]+%.md)%s*$")
    if pf then
      pending = pf
    elseif pending then
      local ch = line:match("^%s*%- ([%w_%.%-]+%.md)%s*$")
      if ch then map[ch:gsub("%.md$", "")] = pending; pending = nil end
    end
  end
  return map
end

local function first_h1_id(name)
  local t = read_file(pandoc.path.join({ project_dir(), name })) or ""
  for _, h in ipairs(heading_lines(t)) do
    if h.level == 1 and h.id then return h.id end
  end
end

local function insert_part_pages(blocks)
  local before = {}   -- ancora del primo capitolo → file di parte
  for chapter, pf in pairs(part_files()) do
    local id = first_h1_id(chapter .. ".md")
    if id then before[id] = pf end
  end
  local out = pandoc.Blocks({})
  local done = 0
  for _, b in ipairs(blocks) do
    if b.t == "Header" and b.level == 1 and before[b.identifier] then
      local txt = read_file(pandoc.path.join({ project_dir(), before[b.identifier] })) or ""
      out:extend(pandoc.read(txt, "markdown").blocks)
      log("parte", "epub", before[b.identifier], b.identifier, "inserita")
      before[b.identifier] = nil
      done = done + 1
    end
    out:insert(b)
  end
  for id, pf in pairs(before) do log("parte", "epub", pf, id, "NON-INSERITA") end
  return out
end

function Pandoc(doc)
  IS_EPUB = quarto and quarto.doc and quarto.doc.is_format and quarto.doc.is_format("epub") or false
  if quarto and quarto.doc and quarto.doc.input_file then
    CUR_FILE = pandoc.path.filename(quarto.doc.input_file):gsub("%.%w+$", "")
  end
  build_index()
  -- Quarto compone il titolo di ogni voce dell'indice laterale con un documento di un solo
  -- capoverso: lì nessun collegamento, solo gli spazi indivisibili
  if #doc.blocks <= 1 then
    doc.blocks = doc.blocks:walk({
      Plain = function(pl) pl.content = process_inlines(pl.content, { nolink = true, where = "titolo" }); return pl end,
      Para = function(pa) pa.content = process_inlines(pa.content, { nolink = true, where = "titolo" }); return pa end,
    })
    return doc
  end
  if IS_EPUB then doc.blocks = insert_part_pages(doc.blocks) end
  -- spazi indivisibili anche nel titolo della pagina (nel sito Quarto vi sposta il titolo del capitolo)
  if doc.meta.title and pandoc.utils.type(doc.meta.title) == "Inlines" then
    doc.meta.title = process_inlines(doc.meta.title, { nolink = true, where = "titolo" })
  end
  -- Quarto toglie dal corpo il titolo del capitolo (diventa il titolo della pagina):
  -- il commento corrente si ricava allora dal nome del file
  STATE.ch = h1_of_file[CUR_FILE]
  if not IS_EPUB then STATE.last = first_h1_id(CUR_FILE .. ".md") end
  doc.blocks = process_blocks(doc.blocks, nil)
  -- registro
  local dir = pandoc.path.join({ project_dir(), "_rinvii" })
  pandoc.system.make_directory(dir, true)
  local fname = (IS_EPUB and "epub-" or "html-") .. CUR_FILE .. ".tsv"
  local fh = io.open(pandoc.path.join({ dir, fname }), "w")
  if fh then
    fh:write(table.concat(LOG, "\n"), "\n")
    fh:close()
  end
  return doc
end
