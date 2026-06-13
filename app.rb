require 'tk'
require 'openssl'
require 'base64'
require 'digest'

# --- セキュリティアルゴリズム設定 ---
KEY = "password_password_password_passw" # 32バイト
IV  = "initialization_v"                 # 16バイト

# 1. AES-256 暗号化
def encrypt_text(plain_text)
  return "エラー: 入力文字が空です" if plain_text.empty?
  cipher = OpenSSL::Cipher.new('AES-256-CBC')
  cipher.encrypt
  cipher.key = KEY
  cipher.iv  = IV
  encrypted = cipher.update(plain_text) + cipher.final
  Base64.strict_encode64(encrypted)
rescue => e
  "暗号化エラー: #{e.message}"
end

# 2. AES-256 復号
def decrypt_text(cipher_text)
  return "エラー: 入力文字が空です" if cipher_text.empty?
  cipher = OpenSSL::Cipher.new('AES-256-CBC')
  cipher.decrypt
  cipher.key = KEY
  cipher.iv  = IV
  decoded = Base64.strict_decode64(cipher_text)
  cipher.update(decoded) + cipher.final
rescue => e
  "復号エラー: 正しい暗号文ではありません"
end

# 3. SHA-256 ハッシュ化（追加）
def hash_text(plain_text)
  return "エラー: 入力文字が空です" if plain_text.empty?
  Digest::SHA256.hexdigest(plain_text)
end


# --- GUI構築 (Ruby/Tk) ---
root = TkRoot.new { title "セキュリティツール (機能切り替え式)" }

# 入力フィールド
TkLabel.new(root, text: "入力テキスト:").pack(anchor: 'w', padx: 10, pady: 5)
entry_input = TkEntry.new(root, width: 60).pack(padx: 10, pady: 5)

# --- アルゴリズム選択（ラジオボタン） ---
TkLabel.new(root, text: "アルゴリズム選択:").pack(anchor: 'w', padx: 10, pady: 5)

# 選択状態を管理する変数（初期値は 'aes'）
mode_var = TkVariable.new('aes')

frame_radio = TkFrame.new(root).pack(pady: 5)
rb_aes = TkRadiobutton.new(frame_radio, text: "AES-256-CBC (可逆)", variable: mode_var, value: 'aes').pack(side: 'left', padx: 20)
rb_sha = TkRadiobutton.new(frame_radio, text: "SHA-256 (不可逆ハッシュ)", variable: mode_var, value: 'sha').pack(side: 'left', padx: 20)

# ボタン配置用のフレーム
frame_buttons = TkFrame.new(root).pack(pady: 10)

# 結果表示フィールド
TkLabel.new(root, text: "処理結果:").pack(anchor: 'w', padx: 10, pady: 5)
entry_output = TkEntry.new(root, width: 60).pack(padx: 10, pady: 5)

# --- ボタンのアクション ---

# 実行（暗号化 / ハッシュ化）ボタン
btn_encrypt = TkButton.new(frame_buttons, text: "実行 (暗号化 / ハッシュ化)") {
  command proc {
    input_str = entry_input.value
    
    if mode_var.value == 'aes'
      entry_output.value = encrypt_text(input_str)
    elsif mode_var.value == 'sha'
      entry_output.value = hash_text(input_str)
    end
  }
}.pack(side: 'left', padx: 10)

# 復号ボタン
btn_decrypt = TkButton.new(frame_buttons, text: "復号 (AES専用)") {
  command proc {
    if mode_var.value == 'sha'
      entry_output.value = "エラー: ハッシュ値は不可逆のため復号できません"
    else
      input_str = entry_input.value
      entry_output.value = decrypt_text(input_str)
    end
  }
}.pack(side: 'left', padx: 10)

# メインループ開始
Tk.mainloop
