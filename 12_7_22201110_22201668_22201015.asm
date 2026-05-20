                                           ; pharmacy stock & billing manager


;   feature 1    - inventory: add / edit / delete / view
;   feature 3    - search by name/company/type, low-stock, near-expiry
;   features 4+5 - new bill, add item, undo last (uses workBill stack),
;                  cancel, finalize
;   feature 6    - view sales history, process return, reports
; capacity = 20 medicines

; capacity = 10 bills


.MODEL SMALL
.STACK 200H

.DATA
;Feature 2: Role-Based User View
  
  
  

; banner & role
bnr      db 13,10,'Pharmacy Stock & Billing Manager',13,10,'$'
rolePr   db 13,10,'Pick role:',13,10     ; Ask who's logging in
         db '  1) Admin (full access)',13,10
         db '  2) Pharmacist (search, billing, history)',13,10
         db 13,10,'Type 1 or 2 then press Enter -> $'

; admin and pharmacist menus
adMenu   db 13,10,'-- ADMIN MENU --',13,10   ;db 13,10 13-is carriage return and 10-line break
         db '  1) Manage inventory',13,10
         db '  2) Search medicine',13,10
         db '  3) Stock & expiry alerts',13,10
         db '  4) New bill',13,10
         db '  5) View sales history',13,10
         db '  6) Process return',13,10
         db '  7) Reports',13,10
         db '  8) Switch role',13,10
         db '  9) Exit',13,10
         db 'Type a number then Enter -> $'

phMenu   db 13,10,'-- PHARMACIST MENU --',13,10
         db '  1) Search medicine',13,10
         db '  2) Stock & expiry alerts',13,10
         db '  3) New bill',13,10
         db '  4) View sales history',13,10
         db '  5) Process return',13,10
         db '  6) Switch role',13,10
         db '  7) Exit',13,10
         db 'Type a number then Enter -> $'

; submenus
invMenu  db 13,10,'-- inventory --',13,10
         db '  1) add a medicine',13,10
         db '  2) edit a medicine',13,10
         db '  3) delete a medicine',13,10
         db '  4) view all medicines',13,10
         db '  5) back',13,10
         db 'Type a number then Enter -> $'

srMenu   db 13,10,'-- search --',13,10
         db '  1) by name',13,10
         db '  2) by company',13,10
         db '  3) by type letter',13,10
         db '  4) back',13,10
         db 'Type a number then Enter -> $'

alMenu   db 13,10,'-- alerts --',13,10
         db '  1) low stock (under 10 units)',13,10
         db '  2) near expiry (you choose cutoff)',13,10
         db '  3) back',13,10
         db 'Type a number then Enter -> $'

bMenu    db 13,10,'-- new bill --   nItems-so-far: $'
bMenu2   db 13,10,'  1) add item',13,10
         db '  2) undo last item',13,10
         db '  3) finalize bill',13,10
         db '  4) cancel bill (restore stock)',13,10
         db 'Type a number then Enter -> $'

rpMenu   db 13,10,'-- reports --',13,10
         db '  1) total sales today (active bills)',13,10
         db '  2) top-selling medicine',13,10
         db '  3) back',13,10
         db 'Type a number then Enter -> $'

; add-medicine
prAdd    db 13,10,'>> adding a new medicine',13,10,'$'
prName   db 13,10,'name (up to 20 chars, then Enter): $'
prComp   db 13,10,'company (up to 15 chars): $'
prType   db 13,10,'type letter [T S C I O]: $'
prBatch  db 13,10,'batch number (up to 4 digits): $'
prPrice  db 13,10,'price in taka (up to 4 digits): $'
prStock  db 13,10,'stock quantity (up to 4 digits): $'
prExpM   db 13,10,'expiry month, 1-12: $'
prExpY   db 13,10,'expiry year, last 2 digits (e.g. 27): $'

prEdit   db 13,10,'>> edit medicine',13,10,'$'
prDel    db 13,10,'>> delete medicine',13,10,'$'
prView   db 13,10,'>> all medicines',13,10,'$'
prIdx    db 13,10,'enter the medicine number, then Enter: $'
prBillNo db 13,10,'enter the bill number, then Enter: $'

; search 
prSrName db 13,10,'enter name (full or part): $'
prSrComp db 13,10,'enter company: $'
prSrType db 13,10,'enter type letter: $'
prCutM   db 13,10,'cutoff month (1-12): $'
prCutY   db 13,10,'cutoff year (last 2 digits): $'

; billing 
prBStart db 13,10,'>> starting a new bill',13,10,'$'
prPickM  db 13,10,'medicine number to add: $'
prQty    db 13,10,'quantity wanted: $'
prDisc   db 13,10,'discount percent for this bill (0-100): $'

; status messages
mAdded     db 13,10,'>> medicine added.',13,10,'$'
mFull      db 13,10,'>> inventory full (20 max).',13,10,'$'
mDeleted   db 13,10,'>> medicine deleted.',13,10,'$'
mEdited    db 13,10,'>> medicine updated.',13,10,'$'
mInvalid   db 13,10,'>> not a valid number.',13,10,'$'
mEmpty     db 13,10,'>> no medicines yet -- add one first.',13,10,'$'
mNoSlot    db 13,10,'>> no active medicine at that number.',13,10,'$'
mNoStock   db 13,10,'>> not enough stock for that quantity.',13,10,'$'
mNoMatch   db 13,10,'>> no matches.',13,10,'$'
mBye       db 13,10,'>> bye!',13,10,'$'
mItemAdd   db 13,10,'>> item added to the bill.',13,10,'$'
mUndoOk    db 13,10,'>> last item undone, stock restored.',13,10,'$'
mUndoEmpty db 13,10,'>> bill is empty, nothing to undo.',13,10,'$'
mCancelled db 13,10,'>> bill cancelled, stock restored.',13,10,'$'
mBillFull  db 13,10,'>> bill already has 5 items (max).',13,10,'$'
mSaved     db 13,10,'>> bill saved to history.',13,10,'$'
mBillsFull db 13,10,'>> sales history full (10 bills).',13,10,'$'
mNoBills   db 13,10,'>> no bills yet.',13,10,'$'
mRefOk     db 13,10,'>> bill refunded, stock restored.',13,10,'$'
mAlready   db 13,10,'>> that bill is already refunded.',13,10,'$'
mBillEmpty db 13,10,'>> bill has no items, add one first.',13,10,'$'

; view labels
sep        db 13,10,'------------------------------$'
lbIdx      db 13,10,'medicine #$'
lbBill     db 13,10,'bill #$'
lbName     db 13,10,'  name    : $'
lbComp     db 13,10,'  company : $'
lbType     db 13,10,'  type    : $'
lbBatch    db 13,10,'  batch   : $'
lbPrice    db 13,10,'  price   : $'
lbStock    db 13,10,'  stock   : $'
lbExp      db 13,10,'  expiry  : $'
lbSlash    db '/$'
lbStatus   db 13,10,'  status  : $'
lbItems    db 13,10,'  items   :$'
lbItemPfx  db 13,10,'    - $'
lbItemSep  db ' x $'
lbEqual    db ' = $'
lbTaka     db ' tk$'
lbSubT     db 13,10,'  subtotal: $'
lbDiscL    db 13,10,'  discount: $'
lbDiscP    db '%$'
lbFinalL   db 13,10,'  final   : $'
lbAct      db 'active$'
lbRef      db 'REFUNDED$'

lbDailyT   db 13,10,'>> total sales (active bills): $'
lbTopMed   db 13,10,'>> top-selling medicine name: $'
lbTopUn    db 13,10,'>> total units sold so far  : $'
lbNoSales  db 13,10,'>> no completed sales yet.',13,10,'$'

; storage
medicines    db 940 dup(' ')      ; 20 records
medCount     db 0

bills        db 320 dup(0)        ; 10 bills 
billCount    db 0

workBill     db 32 dup(0)         ; bill being built

;runtime scratch state (saves passing 5 things in registers)
currentRole  db 0                 ; 1 = admin, 2 = pharmacist
viewIdx      db 0                 ; loop index for view loops
matchCount   db 0                 ; matches found in a search
searchOff    db 0                 ; field offset within record
searchLen    db 0                 ; field length to search
cutoffMon    db 0
cutoffYr     db 0
medIdx       db 0                 ; scratch med index
qtyW         dw 0                 ; scratch quantity
discPct      db 0                 ; current bill discount
medLoop      db 0
billLoop     db 0
itemLoop     db 0
bestIdx      db 0FFh
bestUnits    dw 0
unitsThis    dw 0
queryBuf     db 21 dup(' ')       ; query string for search

;step1-after running in emu first jumps here,shows banner 
.CODE
MAIN PROC
    mov ax, @DATA
    mov ds, ax

    lea dx, bnr
    call print_str
 ;step-2type 1 or 2 press enter korle ekhane ashe
ask_role:
    lea dx, rolePr
    call print_str
    call read_digit
    call newline
    cmp al, '1'
    je sr_admin
    cmp al, '2'
    je sr_pharm
    jmp ask_role
;step-3lets say 1 dilo mane ekhane jump korbe 
sr_admin:
    mov al, 1
    mov currentRole, al
    jmp main_loop
sr_pharm:
    mov al, 2
    mov currentRole, al
 ;stp4-   depending on role pharamcy/admin e jabe in mainloop
main_loop:
    cmp currentRole, 1
    je sa_admin

    ; pharmacist menu
    lea dx, phMenu
    call print_str
    call read_digit
    call newline
    cmp al, '1'
    je m_search
    cmp al, '2'
    je m_alert
    cmp al, '3'
    je m_bill
    cmp al, '4'
    je m_hist
    cmp al, '5'
    je m_ret
    cmp al, '6'
    je ask_role
    cmp al, '7'
    je m_exit
    jmp main_loop

sa_admin:
    lea dx, adMenu
    call print_str
    call read_digit
    call newline
    cmp al, '1'       ;inventory/search;1/2
    je m_inv
    cmp al, '2'
    je m_search
    cmp al, '3'
    je m_alert
    cmp al, '4'
    je m_bill
    cmp al, '5'
    je m_hist
    cmp al, '6'
    je m_ret
    cmp al, '7'
    je m_rep
    cmp al, '8'
    je ask_role
    cmp al, '9'
    je m_exit
    jmp main_loop
 ;step5;lets say inventory dilam,ekhane ashbe
m_inv:
    call inventory_menu ;calls feature 1 inventory menu
    jmp main_loop
m_search:
    call search_menu
    jmp main_loop
m_alert:
    call alerts_menu
    jmp main_loop
m_bill:
    call new_bill
    jmp main_loop
m_hist:
    call view_history
    jmp main_loop
m_ret:
    call process_return
    jmp main_loop
m_rep:
    call show_reports
    jmp main_loop

m_exit:
    lea dx, mBye
    call print_str
    mov ax, 4C00H
    int 21H
MAIN ENDP


;inventory (feature 1)
             ;step6-comes here
inventory_menu PROC NEAR
inv_lp:
    lea dx, invMenu
    call print_str
    call read_digit
    call newline
    cmp al, '1'    ;1-addmedicine;erokom type er option
    je iv_add
    cmp al, '2'     ;2-editmed
    je iv_edit
    cmp al, '3'
    je iv_del
    cmp al, '4'
    je iv_view
    cmp al, '5'
    je iv_back
    jmp inv_lp
iv_add:
    call add_med  ;add_med  ,step7-medicine add kora
    jmp inv_lp
iv_edit:
    call edit_med
    jmp inv_lp
iv_del:
    call delete_med
    jmp inv_lp
iv_view:
    call view_meds
    jmp inv_lp
iv_back:
    ret
inventory_menu ENDP

 ;step8-
add_med PROC NEAR
    lea dx, prAdd
    call print_str

    mov al, medCount
    cmp al, 20
    jge am_full

    mov al, medCount
    call get_record_addr      ; bx -> next free slot
    call read_all_fields   ;chain of commands,name,type,company
    inc medCount

    lea dx, mAdded
    call print_str
    ret
am_full:
    lea dx, mFull
    call print_str
    ret
add_med ENDP


edit_med PROC NEAR
    lea dx, prEdit
    call print_str

    cmp medCount, 0
    je em_empty

    lea dx, prIdx
    call print_str
    call read_index
    call newline

    cmp al, 0
    je em_inv
    cmp al, medCount
    jg em_inv

    dec al
    call get_record_addr

    mov al, [bx+46]
    cmp al, 'Y'
    jne em_noslot

    call read_all_fields

    lea dx, mEdited
    call print_str
    ret
em_inv:
    lea dx, mInvalid
    call print_str
    ret
em_empty:
    lea dx, mEmpty
    call print_str
    ret
em_noslot:
    lea dx, mNoSlot
    call print_str
    ret
edit_med ENDP


delete_med PROC NEAR
    lea dx, prDel
    call print_str

    cmp medCount, 0
    je dm_empty

    lea dx, prIdx
    call print_str
    call read_index
    call newline

    cmp al, 0
    je dm_inv
    cmp al, medCount
    jg dm_inv

    dec al
    call get_record_addr

    mov al, [bx+46]
    cmp al, 'Y'
    jne dm_noslot

    mov al, 'N'
    mov [bx+46], al

    lea dx, mDeleted
    call print_str
    ret
dm_inv:
    lea dx, mInvalid
    call print_str
    ret
dm_empty:
    lea dx, mEmpty
    call print_str
    ret
dm_noslot:
    lea dx, mNoSlot
    call print_str
    ret
delete_med ENDP


view_meds PROC NEAR
    lea dx, prView
    call print_str

    cmp medCount, 0
    je vm_empty

    mov al, 0
    mov viewIdx, al
vm_lp:
    mov al, viewIdx
    cmp al, medCount
    jge vm_done

    mov al, viewIdx
    call get_record_addr
    mov al, [bx+46]
    cmp al, 'Y'
    jne vm_skip

    lea dx, lbIdx
    call print_str
    mov al, viewIdx
    inc al
    call print_byte_dec
    call print_record_at_bx
vm_skip:
    inc viewIdx
    jmp vm_lp
vm_done:
    lea dx, sep
    call print_str
    call newline
    ret
vm_empty:
    lea dx, mEmpty
    call print_str
    ret
view_meds ENDP


; reads name, company, type, batch, price, stock, expM, expY into bx
read_all_fields PROC NEAR
    push ax
    push cx
    push dx
    push di

    lea dx, prName
    call print_str
    mov di, bx
    mov cx, 20
    call read_field

    lea dx, prComp
    call print_str
    mov di, bx
    add di, 20
    mov cx, 15
    call read_field

    lea dx, prType
    call print_str
    mov ah, 1
    int 21h
    mov [bx+35], al
    call consume_cr

    lea dx, prBatch
    call print_str
    mov di, bx
    add di, 36
    mov cx, 4
    call read_field

    lea dx, prPrice
    call print_str
    call read_num
    mov [bx+40], ax

    lea dx, prStock
    call print_str
    call read_num
    mov [bx+42], ax

    lea dx, prExpM
    call print_str
    call read_num
    mov [bx+44], al

    lea dx, prExpY
    call print_str
    call read_num
    mov [bx+45], al

    mov al, 'Y'
    mov [bx+46], al

    pop di
    pop dx
    pop cx
    pop ax
    ret
read_all_fields ENDP


; print all fields of record at bx (preserves bx)
print_record_at_bx PROC NEAR
    push ax
    push cx
    push dx
    push si

    lea dx, lbName
    call print_str
    mov si, bx
    mov cx, 20
    call print_field

    lea dx, lbComp
    call print_str
    mov si, bx
    add si, 20
    mov cx, 15
    call print_field

    lea dx, lbType
    call print_str
    mov ah, 2
    mov dl, [bx+35]
    int 21h

    lea dx, lbBatch
    call print_str
    mov si, bx
    add si, 36
    mov cx, 4
    call print_field

    lea dx, lbPrice
    call print_str
    mov ax, [bx+40]
    call print_num
    lea dx, lbTaka
    call print_str

    lea dx, lbStock
    call print_str
    mov ax, [bx+42]
    call print_num

    lea dx, lbExp
    call print_str
    mov al, [bx+44]
    mov ah, 0
    call print_num
    lea dx, lbSlash
    call print_str
    mov al, [bx+45]
    mov ah, 0
    call print_num

    pop si
    pop dx
    pop cx
    pop ax
    ret
print_record_at_bx ENDP


;search & alerts (feature 3)

search_menu PROC NEAR
sm_lp:
    lea dx, srMenu
    call print_str
    call read_digit
    call newline
    cmp al, '1'
    je sm_name
    cmp al, '2'
    je sm_comp
    cmp al, '3'
    je sm_type
    cmp al, '4'
    je sm_back
    jmp sm_lp
sm_name:
    call search_by_name
    jmp sm_lp
sm_comp:
    call search_by_comp
    jmp sm_lp
sm_type:
    call search_by_type
    jmp sm_lp
sm_back:
    ret
search_menu ENDP


search_by_name PROC NEAR
    cmp medCount, 0
    je sn_empty
    lea dx, prSrName
    call print_str
    lea di, queryBuf
    mov cx, 20
    call clear_buf
    lea di, queryBuf
    mov cx, 20
    call read_field
    mov al, 0
    mov searchOff, al
    mov al, 20
    mov searchLen, al
    call do_substr_search
    ret
sn_empty:
    lea dx, mEmpty
    call print_str
    ret
search_by_name ENDP


search_by_comp PROC NEAR
    cmp medCount, 0
    je sc_empty
    lea dx, prSrComp
    call print_str
    lea di, queryBuf
    mov cx, 15
    call clear_buf
    lea di, queryBuf
    mov cx, 15
    call read_field
    mov al, 20
    mov searchOff, al
    mov al, 15
    mov searchLen, al
    call do_substr_search
    ret
sc_empty:
    lea dx, mEmpty
    call print_str
    ret
search_by_comp ENDP


search_by_type PROC NEAR
    cmp medCount, 0
    je st_empty
    lea dx, prSrType
    call print_str
    mov ah, 1
    int 21h
    mov medIdx, al        ; reuse medIdx as the type letter
    call consume_cr

    mov al, 0
    mov viewIdx, al
    mov al, 0
    mov matchCount, al
st_lp:
    mov al, viewIdx
    cmp al, medCount
    jge st_done

    mov al, viewIdx
    call get_record_addr
    mov al, [bx+46]
    cmp al, 'Y'
    jne st_skip
    mov al, [bx+35]
    cmp al, medIdx
    jne st_skip

    lea dx, lbIdx
    call print_str
    mov al, viewIdx
    inc al
    call print_byte_dec
    call print_record_at_bx
    inc matchCount
st_skip:
    inc viewIdx
    jmp st_lp
st_done:
    cmp matchCount, 0
    je st_no
    lea dx, sep
    call print_str
    call newline
    ret
st_no:
    lea dx, mNoMatch
    call print_str
    ret
st_empty:
    lea dx, mEmpty
    call print_str
    ret
search_by_type ENDP


; runs a substring search using queryBuf as needle.
; uses searchOff/searchLen for the field within each record.
do_substr_search PROC NEAR
    mov al, 0
    mov viewIdx, al
    mov al, 0
    mov matchCount, al
ds_lp:
    mov al, viewIdx
    cmp al, medCount
    jge ds_done

    mov al, viewIdx
    call get_record_addr     ; bx -> record
    mov al, [bx+46]
    cmp al, 'Y'
    jne ds_skip

    ; si -> field start in record
    mov si, bx
    mov al, searchOff
    mov ah, 0
    add si, ax
    mov al, searchLen
    mov ah, 0
    mov cx, ax
    lea di, queryBuf
    call substr_match         ; al = 1 if match, else 0

    cmp al, 0
    je ds_skip

    lea dx, lbIdx
    call print_str
    mov al, viewIdx
    inc al
    call print_byte_dec
    call print_record_at_bx
    inc matchCount
ds_skip:
    inc viewIdx
    jmp ds_lp
ds_done:
    cmp matchCount, 0
    je ds_no
    lea dx, sep
    call print_str
    call newline
    ret
ds_no:
    lea dx, mNoMatch
    call print_str
    ret
do_substr_search ENDP


; substr_match: si = haystack, cx = haystack length,
;               di = needle (space-padded), needle length is up to first space.
; output: al = 1 if needle found in haystack, 0 otherwise.
substr_match PROC NEAR
    push bx
    push cx
    push dx
    push si
    push di

    ; figure out needle length (count chars before first space)
    push di
    mov dx, 0           ; needle length
    mov bx, 20          ; max
sm_nl:
    cmp dx, bx
    jge sm_nldone
    mov al, [di]
    cmp al, ' '
    je sm_nldone
    inc di
    inc dx
    jmp sm_nl
sm_nldone:
    pop di              ; di back to needle start

    cmp dx, 0
    je sm_no            ; empty needle -> no match (avoid spamming)

    ; haystack length is in cx, save it
    mov bx, cx          ; bx = haystack length
    cmp dx, bx
    jg sm_no            ; needle longer than haystack

    ; outer loop: try start positions 0..bx-dx
    mov cx, 0           ; current start
sm_outer:
    mov ax, cx
    add ax, dx
    cmp ax, bx
    jg sm_no

    ; inner: compare dx chars from si+cx against di
    push si
    push di
    push cx
    add si, cx
    mov cx, dx
sm_inner:
    mov al, [si]
    mov ah, [di]
    cmp al, ah
    jne sm_imm
    inc si
    inc di
    loop sm_inner
    ; matched all dx chars
    pop cx
    pop di
    pop si
    mov al, 1
    jmp sm_done
sm_imm:
    pop cx
    pop di
    pop si
    inc cx
    jmp sm_outer

sm_no:
    mov al, 0
sm_done:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
substr_match ENDP


alerts_menu PROC NEAR
am_lp:
    lea dx, alMenu
    call print_str
    call read_digit
    call newline
    cmp al, '1'
    je am_low
    cmp al, '2'
    je am_exp
    cmp al, '3'
    je am_back
    jmp am_lp
am_low:
    call show_low_stock
    jmp am_lp
am_exp:
    call show_near_expiry
    jmp am_lp
am_back:
    ret
alerts_menu ENDP


show_low_stock PROC NEAR
    cmp medCount, 0
    je ls_empty

    mov al, 0
    mov viewIdx, al
    mov al, 0
    mov matchCount, al
ls_lp:
    mov al, viewIdx
    cmp al, medCount
    jge ls_done

    mov al, viewIdx
    call get_record_addr
    mov al, [bx+46]
    cmp al, 'Y'
    jne ls_skip

    mov ax, [bx+42]      ; stock
    cmp ax, 10
    jge ls_skip

    lea dx, lbIdx
    call print_str
    mov al, viewIdx
    inc al
    call print_byte_dec
    call print_record_at_bx
    inc matchCount
ls_skip:
    inc viewIdx
    jmp ls_lp
ls_done:
    cmp matchCount, 0
    je ls_no
    lea dx, sep
    call print_str
    call newline
    ret
ls_no:
    lea dx, mNoMatch
    call print_str
    ret
ls_empty:
    lea dx, mEmpty
    call print_str
    ret
show_low_stock ENDP


show_near_expiry PROC NEAR
    cmp medCount, 0
    je ne_empty

    lea dx, prCutM
    call print_str
    call read_num
    mov cutoffMon, al

    lea dx, prCutY
    call print_str
    call read_num
    mov cutoffYr, al

    mov al, 0
    mov viewIdx, al
    mov al, 0
    mov matchCount, al
ne_lp:
    mov al, viewIdx
    cmp al, medCount
    jge ne_done

    mov al, viewIdx
    call get_record_addr
    mov al, [bx+46]
    cmp al, 'Y'
    jne ne_skip

    ; expiring on or before cutoff?
    mov al, [bx+45]      ; expY
    cmp al, cutoffYr
    jl ne_match
    jg ne_skip
    mov al, [bx+44]      ; expM
    cmp al, cutoffMon
    jg ne_skip

ne_match:
    lea dx, lbIdx
    call print_str
    mov al, viewIdx
    inc al
    call print_byte_dec
    call print_record_at_bx
    inc matchCount
ne_skip:
    inc viewIdx
    jmp ne_lp
ne_done:
    cmp matchCount, 0
    je ne_no
    lea dx, sep
    call print_str
    call newline
    ret
ne_no:
    lea dx, mNoMatch
    call print_str
    ret
ne_empty:
    lea dx, mEmpty
    call print_str
    ret
show_near_expiry ENDP


;billing & undo (features4)


new_bill PROC NEAR
    cmp medCount, 0
    je nb_empty

    cmp billCount, 10
    jge nb_billsFull

    lea dx, prBStart
    call print_str

    mov al, 0
    mov workBill, al        ; nItems = 0
nb_lp:
    lea dx, bMenu
    call print_str
    mov al, workBill
    mov ah, 0
    call print_num
    lea dx, bMenu2
    call print_str
    call read_digit
    call newline
    cmp al, '1'
    je nb_add
    cmp al, '2'
    je nb_undo
    cmp al, '3'
    je nb_fin
    cmp al, '4'
    je nb_can
    jmp nb_lp
nb_add:
    call add_item_to_bill
    jmp nb_lp
nb_undo:
    call undo_last_item
    jmp nb_lp
nb_fin:
    call finalize_bill
    ret
nb_can:
    call cancel_bill
    ret

nb_billsFull:
    lea dx, mBillsFull
    call print_str
    ret
nb_empty:
    lea dx, mEmpty
    call print_str
    ret
new_bill ENDP


add_item_to_bill PROC NEAR
    ; full?
    mov al, workBill
    cmp al, 5
    jge ai_full

    ; pick medicine number
    lea dx, prPickM
    call print_str
    call read_index
    call newline
    cmp al, 0
    je ai_inv
    cmp al, medCount
    jg ai_inv

    dec al
    mov medIdx, al              ; save 0-based med idx
    call get_record_addr        ; bx -> record
    mov al, [bx+46]
    cmp al, 'Y'
    jne ai_noslot

    ; quantity
    lea dx, prQty
    call print_str
    call read_num
    cmp ax, 0
    je ai_inv
    mov qtyW, ax

    ; enough stock?
    mov ax, [bx+42]
    cmp ax, qtyW
    jl ai_nostock

    ; decrement stock
    sub ax, qtyW
    mov [bx+42], ax

    ; line_total = price * qty
    mov ax, [bx+40]
    mov cx, qtyW
    push dx
    mul cx                       ; dx:ax = price * qty (assume fits in ax)
    pop dx

    ; offset within workBill: 1 + nItems*5
    push ax                      ; save line_total
    mov al, workBill
    mov ah, 0
    mov cx, 5
    mul cx
    add ax, 1
    lea si, workBill
    add si, ax                   ; si -> new item slot

    mov al, medIdx
    mov [si], al

    mov ax, qtyW
    mov [si+1], ax

    pop ax                       ; line_total
    mov [si+3], ax

    inc workBill                 ; nItems++

    lea dx, mItemAdd
    call print_str
    ret

ai_full:
    lea dx, mBillFull
    call print_str
    ret
ai_inv:
    lea dx, mInvalid
    call print_str
    ret
ai_noslot:
    lea dx, mNoSlot
    call print_str
    ret
ai_nostock:
    lea dx, mNoStock
    call print_str
    ret
add_item_to_bill ENDP

;feature 5  CANCEL ITEM / UNDO



; undoes last item if any. al = 1 if did, 0 if was empty.
restore_last_item PROC NEAR
    cmp workBill, 0
    je rl_empty

    ; offset of last item: 1 + (nItems-1)*5
    mov al, workBill
    dec al
    mov ah, 0
    mov cx, 5
    mul cx
    add ax, 1
    lea si, workBill
    add si, ax                  ; si -> last item

    mov al, [si]
    mov medIdx, al
    mov ax, [si+1]
    mov qtyW, ax

    ; restore stock
    mov al, medIdx
    call get_record_addr
    mov ax, [bx+42]
    add ax, qtyW
    mov [bx+42], ax

    dec workBill
    mov al, 1
    ret
rl_empty:
    mov al, 0
    ret
restore_last_item ENDP


undo_last_item PROC NEAR
    call restore_last_item
    cmp al, 0
    je ul_no
    lea dx, mUndoOk
    call print_str
    ret
ul_no:
    lea dx, mUndoEmpty
    call print_str
    ret
undo_last_item ENDP


cancel_bill PROC NEAR
cnc_lp:
    call restore_last_item
    cmp al, 0
    jne cnc_lp
    lea dx, mCancelled
    call print_str
    ret
cancel_bill ENDP


finalize_bill PROC NEAR
    cmp workBill, 0
    je fb_empty

    ; subtotal = sum of line_totals
    mov ax, 0
    push ax                       ; subtotal on stack
    mov al, 0
    mov itemLoop, al
fb_sumlp:
    mov al, itemLoop
    cmp al, workBill
    jge fb_sumdone

    mov ah, 0
    mov cx, 5
    mul cx
    add ax, 1+3                   ; offset to line_total
    lea si, workBill
    add si, ax
    pop ax                        ; current subtotal
    add ax, [si]
    push ax                       ; back on stack

    inc itemLoop
    jmp fb_sumlp
fb_sumdone:
    pop ax                        ; ax = subtotal
    lea si, workBill
    mov [si+26], ax

    ; ask discount
    lea dx, prDisc
    call print_str
    call read_num
    cmp ax, 100
    jg fb_inv
    mov [si+28], al

    ; final = subtotal - subtotal * disc / 100
    mov bx, [si+26]               ; subtotal
    mov al, [si+28]
    mov ah, 0
    push bx                       ; save subtotal
    mov bx, ax                    ; bx = disc (small number)
    mov ax, [si+26]
    mul bx                        ; dx:ax = subtotal*disc
    mov bx, 100
    div bx                        ; ax = quotient
    pop bx                        ; subtotal back
    sub bx, ax                    ; bx = final
    lea si, workBill
    mov [si+29], bx

    mov al, 'A'
    mov [si+31], al

    ; copy workBill into bills[billCount]
    mov al, billCount
    mov ah, 0
    mov bx, 32
    mul bx
    lea di, bills
    add di, ax
    lea si, workBill
    mov cx, 32
    call mem_copy
    inc billCount

    mov al, 0
    mov workBill, al

    lea dx, mSaved
    call print_str

    mov al, billCount
    dec al
    call print_bill_idx
    ret

fb_empty:
    lea dx, mBillEmpty
    call print_str
    ret
fb_inv:
    lea dx, mInvalid
    call print_str
    ret
finalize_bill ENDP


;history, returns, reports (feature 6)

view_history PROC NEAR
    cmp billCount, 0
    je vh_empty

    mov al, 0
    mov viewIdx, al
vh_lp:
    mov al, viewIdx
    cmp al, billCount
    jge vh_done
    mov al, viewIdx
    call print_bill_idx
    inc viewIdx
    jmp vh_lp
vh_done:
    lea dx, sep
    call print_str
    call newline
    ret
vh_empty:
    lea dx, mNoBills
    call print_str
    ret
view_history ENDP


; print bill at 0-based index al
print_bill_idx PROC NEAR
    push ax
    push bx
    push cx
    push dx
    push si

    mov billLoop, al              ; remember index
    mov ah, 0
    mov bx, 32
    mul bx
    lea si, bills
    add si, ax                    ; si -> bill

    lea dx, lbBill
    call print_str
    mov al, billLoop
    inc al
    call print_byte_dec

    lea dx, lbStatus
    call print_str
    mov al, [si+31]
    cmp al, 'A'
    je pb_act
    lea dx, lbRef
    call print_str
    jmp pb_items
pb_act:
    lea dx, lbAct
    call print_str

pb_items:
    lea dx, lbItems
    call print_str

    mov al, 0
    mov itemLoop, al
pb_ilp:
    mov al, itemLoop
    cmp al, [si]                  ; nItems
    jge pb_idone

    mov ah, 0
    mov bx, 5
    mul bx
    add ax, 1
    push si
    add si, ax                    ; si -> item

    lea dx, lbItemPfx
    call print_str

    ; med name (look it up by med_idx)
    push si                       ; save item ptr
    mov al, [si]
    call get_record_addr          ; bx -> record
    mov si, bx
    mov cx, 20
    call print_field
    pop si                        ; back to item

    lea dx, lbItemSep
    call print_str
    mov ax, [si+1]
    call print_num

    lea dx, lbEqual
    call print_str
    mov ax, [si+3]
    call print_num
    lea dx, lbTaka
    call print_str

    pop si                        ; back to bill
    inc itemLoop
    jmp pb_ilp
pb_idone:

    lea dx, lbSubT
    call print_str
    mov ax, [si+26]
    call print_num
    lea dx, lbTaka
    call print_str

    lea dx, lbDiscL
    call print_str
    mov al, [si+28]
    mov ah, 0
    call print_num
    lea dx, lbDiscP
    call print_str

    lea dx, lbFinalL
    call print_str
    mov ax, [si+29]
    call print_num
    lea dx, lbTaka
    call print_str

    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_bill_idx ENDP


process_return PROC NEAR
    cmp billCount, 0
    je pr_empty

    call view_history

    lea dx, prBillNo
    call print_str
    call read_index
    call newline

    cmp al, 0
    je pr_inv
    cmp al, billCount
    jg pr_inv

    dec al
    mov billLoop, al              ; bill idx 0-based

    mov ah, 0
    mov bx, 32
    mul bx
    lea si, bills
    add si, ax                    ; si -> bill

    mov al, [si+31]
    cmp al, 'A'
    jne pr_already

    ; restore stock for each item
    mov al, 0
    mov itemLoop, al
pr_lp:
    mov al, itemLoop
    cmp al, [si]
    jge pr_done

    mov ah, 0
    mov bx, 5
    mul bx
    add ax, 1
    push si
    add si, ax                    ; si -> item

    mov al, [si]
    mov medIdx, al
    mov ax, [si+1]
    mov qtyW, ax

    pop si                        ; bill ptr back

    push si
    mov al, medIdx
    call get_record_addr
    mov ax, [bx+42]
    add ax, qtyW
    mov [bx+42], ax
    pop si

    inc itemLoop
    jmp pr_lp
pr_done:
    mov al, 'R'
    mov [si+31], al

    lea dx, mRefOk
    call print_str
    ret

pr_already:
    lea dx, mAlready
    call print_str
    ret
pr_inv:
    lea dx, mInvalid
    call print_str
    ret
pr_empty:
    lea dx, mNoBills
    call print_str
    ret
process_return ENDP


show_reports PROC NEAR
sr_lp:
    lea dx, rpMenu
    call print_str
    call read_digit
    call newline
    cmp al, '1'
    je sr_daily
    cmp al, '2'
    je sr_top
    cmp al, '3'
    je sr_back
    jmp sr_lp
sr_daily:
    call report_daily
    jmp sr_lp
sr_top:
    call report_top
    jmp sr_lp
sr_back:
    ret
show_reports ENDP


report_daily PROC NEAR
    cmp billCount, 0
    je rd_empty

    mov ax, 0
    push ax                       ; running total

    mov al, 0
    mov billLoop, al
rd_lp:
    mov al, billLoop
    cmp al, billCount
    jge rd_done

    mov ah, 0
    mov bx, 32
    mul bx
    lea si, bills
    add si, ax

    mov al, [si+31]
    cmp al, 'A'
    jne rd_skip

    pop ax
    add ax, [si+29]
    push ax
rd_skip:
    inc billLoop
    jmp rd_lp
rd_done:
    pop ax
    cmp ax, 0
    je rd_no

    lea dx, lbDailyT
    call print_str
    call print_num
    lea dx, lbTaka
    call print_str
    call newline
    ret
rd_no:
    lea dx, lbNoSales
    call print_str
    ret
rd_empty:
    lea dx, mNoBills
    call print_str
    ret
report_daily ENDP


report_top PROC NEAR
    cmp billCount, 0
    je rt_empty
    cmp medCount, 0
    je rt_empty

    mov al, 0FFh
    mov bestIdx, al
    mov ax, 0
    mov bestUnits, ax

    mov al, 0
    mov medLoop, al
rt_med:
    mov al, medLoop
    cmp al, medCount
    jge rt_meddone

    call get_record_addr
    mov al, [bx+46]
    cmp al, 'Y'
    jne rt_medskip

    mov ax, 0
    mov unitsThis, ax

    mov al, 0
    mov billLoop, al
rt_bill:
    mov al, billLoop
    cmp al, billCount
    jge rt_billdone

    mov ah, 0
    mov bx, 32
    mul bx
    lea si, bills
    add si, ax
    mov al, [si+31]
    cmp al, 'A'
    jne rt_billskip

    mov al, 0
    mov itemLoop, al
rt_item:
    mov al, itemLoop
    cmp al, [si]
    jge rt_itemdone

    mov ah, 0
    mov bx, 5
    mul bx
    add ax, 1
    push si
    add si, ax
    mov al, [si]
    cmp al, medLoop
    jne rt_itemskip
    mov ax, [si+1]
    add unitsThis, ax
rt_itemskip:
    pop si
    inc itemLoop
    jmp rt_item
rt_itemdone:

rt_billskip:
    inc billLoop
    jmp rt_bill
rt_billdone:

    mov ax, unitsThis
    cmp ax, bestUnits
    jle rt_medskip
    mov bestUnits, ax
    mov al, medLoop
    mov bestIdx, al

rt_medskip:
    inc medLoop
    jmp rt_med
rt_meddone:

    mov al, bestIdx
    cmp al, 0FFh
    je rt_no
    mov ax, bestUnits
    cmp ax, 0
    je rt_no

    lea dx, lbTopMed
    call print_str
    mov al, bestIdx
    call get_record_addr
    mov si, bx
    mov cx, 20
    call print_field

    lea dx, lbTopUn
    call print_str
    mov ax, bestUnits
    call print_num
    call newline
    ret

rt_no:
    lea dx, lbNoSales
    call print_str
    ret
rt_empty:
    lea dx, mNoBills
    call print_str
    ret
report_top ENDP


;helpers

print_str PROC NEAR
    push ax
    mov ah, 9
    int 21h
    pop ax
    ret
print_str ENDP


newline PROC NEAR
    push ax
    push dx
    mov ah, 2
    mov dl, 13
    int 21h
    mov ah, 2
    mov dl, 10
    int 21h
    pop dx
    pop ax
    ret
newline ENDP


; reads first key, then drains rest of the line. returns the first key in al.
read_digit PROC NEAR
    push bx
    mov ah, 1
    int 21h
    mov bl, al
rdig_dr:
    cmp al, 13
    je rdig_done
    mov ah, 1
    int 21h
    jmp rdig_dr
rdig_done:
    mov al, bl
    pop bx
    ret
read_digit ENDP


; reads chars (and discards them) until enter is pressed.
consume_cr PROC NEAR
    push ax
cc_lp:
    mov ah, 1
    int 21h
    cmp al, 13
    jne cc_lp
    pop ax
    ret
consume_cr ENDP


; reads up to cx chars into [di], stops on enter, pads with spaces.
; emits a newline after the user finishes typing.
read_field PROC NEAR
    push ax
    push bx
    push cx
    push dx
    push di

    mov dx, cx
    mov bx, 0
rf_rd:
    cmp bx, dx
    jge rf_pad
    mov ah, 1
    int 21h
    cmp al, 13
    je rf_pad
    mov [di], al
    inc di
    inc bx
    jmp rf_rd
rf_pad:
    cmp bx, dx
    jge rf_done
    mov al, ' '
    mov [di], al
    inc di
    inc bx
    jmp rf_pad
rf_done:
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    call newline
    ret
read_field ENDP


; prints cx chars at [si].
print_field PROC NEAR
    push ax
    push cx
    push dx
    push si
    cmp cx, 0
    je pf_done
pf_lp:
    mov dl, [si]
    mov ah, 2
    int 21h
    inc si
    loop pf_lp
pf_done:
    pop si
    pop dx
    pop cx
    pop ax
    ret
print_field ENDP


; reads a non-negative decimal number, up to 4 digits, returns it in ax.
; on invalid or empty input ax = 0. always consumes input through enter.
read_num PROC NEAR
    push bx
    push cx
    push dx

    mov ax, 0
    mov bl, 1                 ; valid flag
    mov cx, 0                 ; digit count

rn_lp:
    push ax
    mov ah, 1
    int 21h
    mov dl, al
    pop ax

    cmp dl, 13
    je rn_done
    cmp dl, '0'
    jl rn_bad
    cmp dl, '9'
    jg rn_bad
    cmp cx, 4
    jge rn_bad
    sub dl, '0'
    mov dh, 0

    push dx
    mov dx, 10
    mul dx                    ; dx:ax = ax * 10
    pop dx
    add ax, dx

    inc cx
    jmp rn_lp
rn_bad:
    mov bl, 0
    jmp rn_lp
rn_done:
    cmp cx, 0
    je rn_zero
    cmp bl, 0
    je rn_zero
    jmp rn_exit
rn_zero:
    mov ax, 0
rn_exit:
    pop dx
    pop cx
    pop bx
    call newline
    ret
read_num ENDP


; prints ax as 1-5 digit decimal.
print_num PROC NEAR
    push ax
    push bx
    push cx
    push dx

    cmp ax, 0
    jne pn_nz
    mov ah, 2
    mov dl, '0'
    int 21h
    jmp pn_exit
pn_nz:
    mov cx, 0
    mov bx, 10
pn_div:
    mov dx, 0
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne pn_div
pn_pr:
    pop dx
    add dl, '0'
    mov ah, 2
    int 21h
    loop pn_pr
pn_exit:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_num ENDP


; prints al (0..99) as 1-2 digit decimal.
print_byte_dec PROC NEAR
    push ax
    push bx
    push dx
    mov ah, 0
    mov bl, 10
    div bl
    cmp al, 0
    je pbd_one
    push ax
    add al, '0'
    mov dl, al
    mov ah, 2
    int 21h
    pop ax
pbd_one:
    mov dl, ah
    add dl, '0'
    mov ah, 2
    int 21h
    pop dx
    pop bx
    pop ax
    ret
print_byte_dec ENDP


; reads up to 2 digit decimal number. ax = value (1..99) or 0 if empty/invalid.
; consumes input through enter.
read_index PROC NEAR
    push bx
    push cx
    push dx
    mov bl, 0
    mov bh, 1
    mov cl, 0
ri_lp:
    mov ah, 1
    int 21h
    cmp al, 13
    je ri_done
    cmp al, '0'
    jl ri_bad
    cmp al, '9'
    jg ri_bad
    cmp cl, 2
    jge ri_bad
    sub al, '0'

    mov ch, al
    mov al, bl
    mov ah, 0
    mov dl, 10
    mul dl
    add al, ch
    mov bl, al
    inc cl
    jmp ri_lp
ri_bad:
    mov bh, 0
    jmp ri_lp
ri_done:
    cmp cl, 0
    je ri_zero
    cmp bh, 0
    je ri_zero
    mov al, bl
    jmp ri_exit
ri_zero:
    mov al, 0
ri_exit:
    pop dx
    pop cx
    pop bx
    ret
read_index ENDP


; al (0-based) -> bx = address of medicines[al]
get_record_addr PROC NEAR
    push ax
    push dx
    mov ah, 0
    mov dx, 47
    mul dx
    lea bx, medicines
    add bx, ax
    pop dx
    pop ax
    ret
get_record_addr ENDP


; clears cx bytes starting at [di] to space.
clear_buf PROC NEAR
    push ax
    push cx
    push di
    cmp cx, 0
    je cb_done
cb_lp:
    mov al, ' '
    mov [di], al
    inc di
    loop cb_lp
cb_done:
    pop di
    pop cx
    pop ax
    ret
clear_buf ENDP


; copies cx bytes from [si] to [di].
mem_copy PROC NEAR
    push ax
    push cx
    push si
    push di
    cmp cx, 0
    je mc_done
mc_lp:
    mov al, [si]
    mov [di], al
    inc si
    inc di
    loop mc_lp
mc_done:
    pop di
    pop si
    pop cx
    pop ax
    ret
mem_copy ENDP


END MAIN