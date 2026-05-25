(module

  (memory (export "memory") 3)

  (func $rcom_r
    (param $depth_max i32)
    (param $depth i32)
    (param $iptr i32)
    (param $optr i32)
    (result i32)

    (local $ch i32)

    ;; flag as invalid if too deep
    local.get $depth_max
    local.get $depth
    i32.lt_u
    if
      i32.const -1
      return
    end

    ;; load the char
    local.get $iptr
    i32.load8_u
    local.tee $ch

    ;; stop on EOS(null byte)
    i32.const 0
    i32.eq
    if
      local.get $optr
      i32.const 0
      i32.store8
      local.get $optr
      return
    end

    ;; deepen if '('
    local.get $ch
    i32.const 0x0000_0028
    i32.eq
    if
      local.get $depth_max
      local.get $depth
      i32.const 1
      i32.add
      local.get $iptr
      i32.const 1
      i32.add
      local.get $optr
      return_call $rcom_r
    end

    ;; flatten if ')' and depth > 0
    local.get $ch
    i32.const 0x0000_0029
    i32.eq
    i32.const 0
    local.get $depth
    i32.lt_u
    i32.and
    if
      local.get $depth_max
      local.get $depth
      i32.const 1
      i32.sub
      local.get $iptr
      i32.const 1
      i32.add
      local.get $optr
      return_call $rcom_r
    end

    ;; reject if ')' and depth < 1
    local.get $ch
    i32.const 0x0000_0029
    i32.eq
    local.get $depth
    i32.const 1
    i32.lt_u
    i32.and
    if
      i32.const -1
      return
    end

    ;; ignore if 0 < depth(comments)
    i32.const 0
    local.get $depth
    i32.lt_u
    if
      local.get $depth_max
      local.get $depth
      local.get $iptr
      i32.const 1
      i32.add
      local.get $optr
      return_call $rcom_r
    end

    ;; copy the ch
    local.get $optr
    local.get $ch
    i32.store8

    ;; process the next
    local.get $depth_max
    local.get $depth
    local.get $iptr
    i32.const 1
    i32.add
    local.get $optr
    i32.const 1
    i32.add
    return_call $rcom_r
  )

  (func $rcom (export "rcom")
    (param $depth_max i32)
    (param $iptr i32)
    (param $optr i32)
    (result i32)

    local.get $depth_max
    i32.const 0
    local.get $iptr
    local.get $optr

    call $rcom_r
  )

)
