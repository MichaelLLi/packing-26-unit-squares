import SqClass

/-! Class (1, 8, 15, 26) of the board `rows565`.  Certificate file: SHA-256 e0e5569ed2d85900189bd856e7646761b151c08e4d4896d5a57a8690d245048d. -/

namespace SqCheck.Classes_rows565

theorem C_1_8_15_26 :
    classOKStr board565 (1, 8, 15, 26) (include_str "../ndtest/certs/real.cert") = true := by
  native_decide

end SqCheck.Classes_rows565
