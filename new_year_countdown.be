# @name New Year Countdown
# @desc New Year countdown & fireworks
# @author Custom Flow & Benjen Zareth
# @version 1.2
# @config blink bool "Blinking colon" default=false
# @config demo bool "Demo mode" default=false
# @config showdays number "Anzeigen ab x Tagen vorher (0 = immer)" default=30 min=0 max=365 unit=days
# @config takeover number "Takeover before midnight" default=60 min=0 max=240 unit=min
# @config celebrate number "Celebration duration" default=15 min=1 max=60 unit=min

class NewYearApp
  var blink, tk_s, cb_s
  var clock_ok, rem_ms, anc, ty
  var active_lock, demo_on, d0
  var f3, f5, f6, icon, f10, s24

  def init()
    self.blink = store.get("blink") == true
    var tk = store.get("takeover")
    if tk == nil tk = 60 elif tk < 0 tk = 0 elif tk > 240 tk = 240 end
    self.tk_s = int(tk) * 60
    var cb = store.get("celebrate")
    if cb == nil cb = 15 elif cb < 1 cb = 1 elif cb > 60 cb = 60 end
    self.cb_s = int(cb) * 60
    self.clock_ok = false
    self.rem_ms = 0
    self.anc = 0
    self.ty = 2027
    self.active_lock = false
    self.demo_on = store.get("demo") == true
    self.d0 = now_ms()
    self.f3 = {
      '0':[3,7,5,5,5,7],'1':[3,2,6,2,2,7],'2':[3,7,1,7,4,7],'3':[3,7,1,7,1,7],
      '4':[3,5,5,7,1,1],'5':[3,7,4,7,1,7],'6':[3,7,4,7,5,7],'7':[3,7,1,2,2,2],
      '8':[3,7,5,7,5,7],'9':[3,7,5,7,1,7],'d':[3,1,1,7,5,7],'h':[3,4,4,7,5,5],
      'm':[3,0,7,7,5,5],':':[1,0,1,0,1,0],' ':[2,0,0,0,0,0]
    }
    self.f5 = {
      '0':[5,14,27,27,27,27,14],'1':[5,12,28,12,12,12,30],'2':[5,30,3,14,24,24,31],
      '3':[5,30,3,14,3,3,30],'4':[5,27,27,31,3,3,3],'5':[5,31,24,30,3,3,30],
      '6':[5,14,24,30,27,27,14],'7':[5,31,3,6,6,6,6],'8':[5,14,27,14,27,27,14],
      '9':[5,14,27,15,3,3,14],'A':[5,14,27,31,27,27,27],'E':[5,31,24,30,24,24,31],
      'H':[5,27,27,31,27,27,27],'N':[6,51,59,63,55,51,51],'P':[5,30,27,30,24,24,24],
      'R':[5,30,27,30,27,27,27],'W':[5,27,27,27,31,31,10],'Y':[6,51,51,30,12,12,12],
      ':':[2,0,3,0,0,3,0],'!':[2,3,3,3,3,0,3],' ':[3,0,0,0,0,0,0]
    }
    self.f6 = {
      '0':[30,51,51,51,51,51,30],'1':[12,28,12,12,12,12,30],'2':[62,3,3,30,48,48,63],
      '3':[62,3,3,30,3,3,62],'4':[51,51,51,63,3,3,3],'5':[63,48,48,62,3,3,62],
      '6':[30,48,48,62,51,51,30],'7':[63,3,6,12,12,12,12],'8':[30,51,51,30,51,51,30],
      '9':[30,51,51,31,3,3,30]
    }
    self.icon = [
      "0000000000000000000000000001000000020000000200000003000000000000",
      "0000000000000000000100000011100000010000000200000000000000000000",
      "0000000002010200001210000121210000121000020102000000000000000000",
      "1002001002000200000300002030302000030000020002001002001000000000",
      "0000000030030030000000000000000030000030000000000303030000000000"
    ]
    # Neon-Verlauf fuer die letzten 10 Sekunden: Magenta -> Violett -> Blau -> Cyan -> Gruen -> Gelb -> Rot
    self.f10 = [0xFF2BD6,0xB44DFF,0x5C6CFF,0x00B7FF,0x00F0FF,0x00FFB0,0x7CFF4D,0xFFEE00,0xFF9900,0xFF2222]
    self.s24 = [0,26,50,71,87,97,100,97,87,71,50,26,0,-26,-50,-71,-87,-97,-100,-97,-87,-71,-50,-26]
  end

  def is_leap(y) return (y % 4 == 0 && y % 100 != 0) || y % 400 == 0 end

  def month_days(y, m)
    if m == 2 return self.is_leap(y) ? 29 : 28 end
    if m == 4 || m == 6 || m == 9 || m == 11 return 30 end
    return 31
  end

  def calc_state(yy, mm, dd, hr, mi, sc, sub)
    var sod = hr * 3600 + mi * 60 + sc
    if mm == 1 && dd == 1 && sod < self.cb_s return [-(sod * 1000 + sub), yy] end
    var rd = self.month_days(yy, mm) - dd
    var m = mm + 1
    while m <= 12 rd += self.month_days(yy, m) m += 1 end
    return [(rd * 86400 + 86400 - sod) * 1000 - sub, yy + 1]
  end

  def demo_rem(el)
    var t = el % 50000
    if t < 5500 return 1053120000 - t end
    if t < 9500 return 52338000 - (t - 5500) end
    if t < 13500 return 2550000 - (t - 9500) end
    if t < 17500 return 35000 - (t - 13500) end
    return 10000 - (t - 17500)
  end

  def should_show()
    if self.demo_on || self.active_lock return true end
    if !self.clock_ok return true end
    var sd = store.get("showdays")
    if sd == nil sd = 30 elif sd < 0 sd = 0 elif sd > 365 sd = 365 end
    if int(sd) == 0 return true end
    return self.rem_ms <= int(sd) * 86400 * 1000
  end

  def loop()
    var ems = epoch_ms()
    var yy = year()
    var mm = month()
    var dd = day()
    var hr = hour()
    var mi = minute()
    if ems < 0 || yy < 2020 || mm < 1 || dd < 1 || hr < 0 || mi < 0
      self.clock_ok = false
      return
    end
    var st = self.calc_state(yy, mm, dd, hr, mi, (ems / 1000) % 60, ems % 1000)
    self.rem_ms = st[0]
    self.ty = st[1]
    self.anc = now_ms()
    self.clock_ok = true
    var rs = self.rem_ms / 1000
    var want = self.demo_on || (self.tk_s > 0 && rs <= self.tk_s && rs > -self.cb_s)
    if want && !self.active_lock
      self.active_lock = true
      rotation.show()
      rotation.pause()
    elif !want && self.active_lock
      self.active_lock = false
      rotation.resume()
    elif want
      rotation.pause()
    end
  end

  def on_button(btn)
    if btn != "select" return false end
    self.demo_on = !self.demo_on
    self.d0 = now_ms()
    if self.demo_on
      self.active_lock = true
      rotation.show()
      rotation.pause()
    else
      self.active_lock = false
      rotation.resume()
    end
    return true
  end

  def scol(hex, pct)
    if pct <= 0 return 0 end
    if pct >= 100 return hex end
    var r = (((hex >> 16) & 255) * pct) / 100
    var g = (((hex >> 8) & 255) * pct) / 100
    var b = ((hex & 255) * pct) / 100
    return (r << 16) | (g << 8) | b
  end

  def hsv(h, vp)
    h = h % 360
    if h < 0 h += 360 end
    var seg = h / 60
    var x = (255 * (h % 60)) / 60
    var y = 255 - x
    var r = 0
    var g = 0
    var b = 0
    if seg == 0 r = 255 g = x
    elif seg == 1 r = y g = 255
    elif seg == 2 g = 255 b = x
    elif seg == 3 g = y b = 255
    elif seg == 4 r = x b = 255
    else r = 255 b = y
    end
    var col = (r << 16) | (g << 8) | b
    return vp < 100 ? self.scol(col, vp) : col
  end

  def pset(x, y, c)
    if x >= 0 && x < 32 && y >= 0 && y < 8 pixel(x, y, c) end
  end

  def hsh(n) return (((n * 1103515245 + 12345) & 0x7FFFFFFF) >> 8) & 0xFFFF end
  def p2(n) return n < 10 ? "0" + str(n) : str(n) end

  def tw(font, s, df)
    var w = 0
    var n = size(s)
    var i = 0
    while i < n
      var d = font.find(s[i])
      w += d != nil ? d[0] : df
      if i < n - 1 w += 1 end
      i += 1
    end
    return w
  end

  def dg(x, y, cw, rows, off, h, col)
    var r = 0
    while r < h
      var bits = rows[r + off]
      var c = 0
      while c < cw
        if ((bits >> (cw - 1 - c)) & 1) == 1 self.pset(x + c, y + r, col) end
        c += 1
      end
      r += 1
    end
  end

  def d3(x, y, s, col)
    var cx = x
    var i = 0
    while i < size(s)
      var d = self.f3.find(s[i])
      if d != nil self.dg(cx, y, d[0], d, 1, 5, col) cx += d[0] + 1
      else cx += 4
      end
      i += 1
    end
  end

  def d5(x, y, ch, col)
    var d = self.f5.find(ch)
    if d == nil return 5 end
    self.dg(x, y, d[0], d, 1, 6, col)
    return d[0]
  end

  def d6(s, y, col)
    var n = size(s)
    var cx = (32 - (n * 6 + (n - 1) * 2)) / 2
    var i = 0
    while i < n
      var g = self.f6.find(s[i])
      if g != nil self.dg(cx, y, 6, g, 0, 7, col) end
      cx += 8
      i += 1
    end
  end

  def bar(x0, w, nv, dv, col)
    if nv < 0 nv = 0 elif nv > dv nv = dv end
    var sc = (nv * w * 100) / dv
    var full = sc / 100
    var frac = sc % 100
    var i = 0
    while i < w
      if i < full self.pset(x0 + i, 7, col)
      elif i == full && frac > 5 self.pset(x0 + i, 7, self.scol(col, 20 + (frac * 80) / 100))
      else self.pset(x0 + i, 7, 0x16161C)
      end
      i += 1
    end
  end

  def draw_icon(ams)
    var fr = self.icon[((ams % 2000) / 400) % 5]
    var hue = ((ams / 2000) * 75 + 260) % 360
    var c1 = self.hsv(hue, 100)
    var c2 = self.hsv(hue + 40, 75)
    var c3 = self.hsv(hue + 80, 35)
    var i = 0
    while i < 64
      var v = fr[i]
      if v == "1" self.pset(i % 8, i / 8, c1)
      elif v == "2" self.pset(i % 8, i / 8, c2)
      elif v == "3" self.pset(i % 8, i / 8, c3)
      end
      i += 1
    end
  end

  def fw(tms, dim)
    var s24 = self.s24
    var s = 0
    while s < 5
      var per = 1700 + (s % 3) * 350
      var sh = tms + s * 430
      var lt = sh % per
      var bid = (sh / per) * 13 + s * 7
      var cx = 3 + (self.hsh(bid + 1) % 26)
      var cy = 1 + (self.hsh(bid + 2) % 4)
      var hue = self.hsh(bid + 3) % 360
      var c1 = self.hsv(hue, 100)
      var c2 = self.hsv(hue + 45, 100)
      if lt < 450
        var ry = 7 - (lt * (7 - cy)) / 450
        self.pset(cx, ry, self.scol(0xFFFFFF, dim))
        self.pset(cx, ry + 1, self.scol(c1, (65 * dim) / 100))
        self.pset(cx, ry + 2, self.scol(c1, (25 * dim) / 100))
      else
        var bt = ((lt - 450) * 100) / (per - 450)
        if bt < 95
          var fade = ((100 - bt) * dim) / 100
          if bt < 12 self.pset(cx, cy, self.scol(0xFFFFFF, ((12 - bt) * dim) / 12)) end
          var r = 0
          while r < 8
            var ai = (r * 3 + (bid % 3)) % 24
            var spd = 26 + (self.hsh(bid + 10 + r) % 24)
            var px = cx + (s24[(ai + 6) % 24] * spd * bt * 14) / 1000000
            var py = cy + (s24[ai] * spd * bt * 85) / 10000000 + (bt * bt * 22) / 100000
            var tw = (((tms / 55) + r + s) % 3 == 0) ? 100 : 70
            self.pset(px, py, self.scol(r % 2 == 0 ? c1 : c2, (fade * tw) / 100))
            r += 1
          end
        end
      end
      s += 1
    end
  end

  def bg(col)
    var y = 0
    while y < 8
      var x = 0
      while x < 32 pixel(x, y, col) x += 1 end
      y += 1
    end
  end

  def draw()
    clear()
    var nms = now_ms()
    if !self.clock_ok && !self.demo_on
      text(4, 6, "TIME", 0xFF3DDC)
      return
    end
    var rms = self.demo_on ? self.demo_rem(nms - self.d0) : self.rem_ms - (nms - self.anc)
    var s24 = self.s24
    if rms <= 0
      var el = -rms
      if el < 1500
        var u = (el * 100) / 1500
        var fl = 100 - (u * 160) / 100
        if fl > 5 self.bg(self.scol(0xFFF3C4, (fl * 55) / 100)) end
        var rad = (u * 22) / 100
        var a = 0
        while a < 24
          self.pset(15 + (s24[(a + 6) % 24] * rad) / 100, 3 + (s24[a] * rad * 45) / 10000, self.hsv(a * 15 + (el * 3) / 10, 100 - (u * 60) / 100))
          a += 1
        end
        self.d6("0", 0, u < 35 ? 0xFFFFFF : 0xFF3DDC)
        return
      end
      var cyc = (el - 1500) % 19500
      if cyc < 5000
        self.fw(el, 100)
      elif cyc < 14500
        self.fw(el, 32)
        var msg = "HAPPY NEW YEAR " + str(self.ty) + "!"
        var cx = 32 - (((cyc - 5000) * (36 + self.tw(self.f5, msg, 5))) / 9500)
        var i = 0
        while i < size(msg)
          cx += self.d5(cx, 1, msg[i], self.hsv(i * 22 - (el * 14) / 100, 100)) + 1
          i += 1
        end
      else
        self.fw(el, 55)
        var yr = str(self.ty)
        var i = 0
        while i < 4 self.d5(4 + i * 6, 1, yr[i], self.hsv(40 + i * 35 + (el * 6) / 100, 100)) i += 1 end
      end
      return
    end
    if rms <= 10000
      var sec = (rms + 999) / 1000
      if sec < 1 sec = 1 elif sec > 10 sec = 10 end
      var age = rms % 1000 == 0 ? 0 : 1000 - (rms % 1000)
      var bcol = self.f10[10 - sec]
      if age < 180 self.bg(self.scol(0xFFFFFF, ((180 - age) * 45) / 180)) end
      var rad = 3 + (age * 14) / 1000
      var fade = 100 - (age * 115) / 1000
      if fade > 0
        var r = 0
        while r < 12
          var ai = (r * 2 + sec) % 24
          self.pset(15 + (s24[(ai + 6) % 24] * rad) / 100, 3 + (s24[ai] * rad * 45) / 10000, self.scol(r % 2 == 0 ? bcol : 0xFFFFFF, fade))
          r += 1
        end
      end
      self.d6(str(sec), 0, age < 120 ? 0xFFFFFF : bcol)
      return
    end
    var rs = rms / 1000
    var bon = !self.blink || ((nms / 500) % 2 == 0)
    if rms <= 60000
      var sec = (rms + 999) / 1000
      if sec > 59 sec = 59 end
      # Cyan -> Magenta waehrend die Minute runterlaeuft
      var col = self.hsv(190 + (60 - sec) * 2, 100)
      var i = 0
      while i < 6
        var step = (nms / 500) + i
        var sx = i < 3 ? (self.hsh(i * 11 + step) % 8) : 24 + (self.hsh(i * 13 + step) % 8)
        var ph = (nms + i * 210) % 600
        var br = ph < 300 ? (ph * 80) / 300 : ((600 - ph) * 80) / 300
        self.pset(sx, self.hsh(i * 17 + step) % 8, self.hsv(i * 60 + nms / 20, br))
        i += 1
      end
      self.d6(self.p2(sec), 0, col)
      return
    end
    if rms <= 3600000
      var mm = self.p2(rs / 60)
      var ss = self.p2(rs % 60)
      var i = 0
      while i < 4
        var ph = (nms + i * 400) % 1600
        var br = 25 + (ph < 800 ? (ph * 55) / 800 : ((1600 - ph) * 55) / 800)
        self.pset(i < 2 ? i : (i == 2 ? 30 : 31), i % 2 == 0 ? 1 : 4, self.hsv(nms / 12 + i * 90, br))
        i += 1
      end
      var cx = 3
      cx += self.d5(cx, 0, mm[0], 0xFF3DDC) + 1
      cx += self.d5(cx, 0, mm[1], 0xFF3DDC) + 1
      cx += self.d5(cx, 0, ":", bon ? 0xFFFFFF : 0x333333) + 1
      cx += self.d5(cx, 0, ss[0], 0x00E5FF) + 1
      self.d5(cx, 0, ss[1], 0x00E5FF)
      self.bar(0, 30, rs, 3600, self.hsv(190 + ((3600 - rs) * 120) / 3600, 100))
      return
    end
    if rms <= 86400000
      var sc = bon ? 0x888899 : 0x262630
      self.d3(2, 1, self.p2(rs / 3600), 0xFF3DDC)
      self.d3(10, 1, ":", sc)
      self.d3(12, 1, self.p2((rs % 3600) / 60), 0x00E5FF)
      self.d3(20, 1, ":", sc)
      self.d3(22, 1, self.p2(rs % 60), 0xFFFFFF)
      self.bar(0, 24, rs, 86400, self.hsv(200 + ((86400 - rs) * 130) / 86400, 100))
      return
    end
    self.draw_icon(nms)
    var hs = self.p2((rs % 86400) / 3600) + "h"
    if (nms % 6000) < 3600
      var ds = str(rs / 86400) + "d"
      var fw = self.tw(self.f3, ds + " " + hs, 3)
      if fw <= 23
        var x0 = 32 - fw
        self.d3(x0, 1, ds, 0xFF3DDC)
        self.d3(x0 + self.tw(self.f3, ds, 3) + 2, 1, hs, 0x00E5FF)
      else
        self.d3(32 - self.tw(self.f3, ds, 3), 1, ds, 0xFF3DDC)
      end
    else
      var ms = self.p2((rs % 3600) / 60) + "m"
      var x0 = 32 - (self.tw(self.f3, hs, 3) + 1 + self.tw(self.f3, ms, 3))
      self.d3(x0, 1, hs, 0x00E5FF)
      self.d3(x0 + self.tw(self.f3, hs, 3) + 1, 1, ms, 0xB07CFF)
    end
    # Fortschrittsbalken: Violett/Pink, leicht animiert
    self.bar(9, 23, rs > 1987200 ? 1987200 : rs, 1987200, self.hsv(290 + (nms / 40) % 60, 100))
  end
end

return NewYearApp()
