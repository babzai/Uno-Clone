local PlayerCount
local CurrentTurn
local SelectedCard

local Players = {}
local Deck = {}
local Pile = {}

local StartingHandSize = 7

local Color = {
	["WILD"] = 37,
	["RED"] = 31,
	["BLUE"] = 36,
	["YELLOW"] = 33,
	["GREEN"] = 32,
}

local SpecialCardsColored = {
	"SKIP",
	"REVERSE",
	"DRAW_TWO",
}

local SpecialCardsNonColored = {
	"WILD",
	"DRAW_FOUR",
}

function NewNumberCard(num, col)

	local NewCard = {num, col}

	table.insert(Deck, NewCard)

end

function ShuffleDeck()

	local ShuffledDeck = {}
	for i, v in ipairs(Deck) do
		local pos = math.random(1, #ShuffledDeck+1)
		table.insert(ShuffledDeck, pos, v)
	end
	Deck = ShuffledDeck

end

function TakeFromDeck(tbl)

	table.insert(tbl, Deck[1])
	table.remove(Deck, 1)

end

function TakeMultipleFromDeck(tbl, count)

	for i=1, count do
	
		TakeFromDeck(tbl)
	
	end

end

function WildCardColorSelection(Card)

	local IsntBot = Players[CurrentTurn][1] == 1
	
	local SelectedColor

	if IsntBot then
	
			--allow player to select color
			
			local ColorSelectable = {
				r = 31,
				b = 36,
				y = 33,
				g = 32,
				R = 31,
				B = 36,
				Y = 33,
				G = 32,
			}
				
			
			print("Type and enter R for Red, B for Blue, Y for Yellow, or G for Green.")
			SelectedColor = io.read(1)
			
			-- io.stdin:read'*l'
			
			-- print(SelectedColor)
			SelectedColor = ColorSelectable[SelectedColor]
			-- print(SelectedColor)
			
			if not SelectedColor then
				SelectedColor = Color[ColorSelectable[math.random(1,4) ]]
			end
	
	else
	
		--choose random color from cards owned
		
		local Hand = Players[CurrentTurn][2]
		local OwnedColors = { }
		
		for i, crd in pairs(Hand) do
		
			local CardColor = crd[2]
			
			if CardColor ~= Color.WILD then
				table.insert(OwnedColors, CardColor)
			end
		
		end
		
		if #OwnedColors > 1 then
			SelectedColor = OwnedColors[math.random(1, #OwnedColors)]
		else
			SelectedColor = OwnedColors[1]
		end
	
	end
	
	Card[2] = SelectedColor

end

function PileToDeck()

	if #Pile <= 2 then
	
		print("Not enough cards in play!")
		Players = {}
		print("Press enter to play again!")
		io.stdin:read'*l'
		Start()
		return
	end

	Deck = Pile
	ShuffleDeck()
	Pile = {}
	
	for i, Card in pairs(Deck) do
	
		local CardValue = Card[1]

		if CardValue == "WILD" or CardValue == "DRAW_FOUR" then
			Card[2] = Color.WILD
		end

	end
	
	TakeFromDeck(Pile)
	while Pile[#Pile][2] == Color.WILD do
		TakeFromDeck(Pile)
	end
	
end

function PrintCard(card)

	for x, c in pairs(Color) do

		if c == card[2] then
			os.execute('echo ['..c..'m'..card[1]..", "..x)
			goto SkipError
		end
	
	end
	-- print(card[1])
	-- print(card[2])
	-- warn("Card has no color!")
	card[2] = Color.WILD
	::SkipError::

	os.execute('echo | set /p=[37m')

end

function CanCardBePlayed(Card)

	if #Deck <= 0 then
		print("Shuffling Pile into Deck.")
		PileToDeck()
	end

	local CardValue = Card[1]
	local CardColor = Card[2]
	
	local PileCardValue = Pile[#Pile][1]
	local PileCardColor = Pile[#Pile][2]
	
	if CardValue == PileCardValue or CardColor == Color.WILD or PileCardColor == Color.WILD or CardColor == PileCardColor then
		return true
	end
	return false

end

function DrawXCards(num)
	
	local NextPlayer = CurrentTurn + 1
	
	if NextPlayer > #Players then
	
		NextPlayer = 1
	
	end
	
	local Hand = Players[NextPlayer][2]
	
	TakeMultipleFromDeck(Hand, num)
	
end

local CardFunctions = {}

function CardFunctions.SKIP()

	CurrentTurn = CurrentTurn + 1
	
	if CurrentTurn > #Players then
	
		CurrentTurn = 2
	
	end

end

function CardFunctions.REVERSE()

	if #Players > 2 then
	
		local ReversedPlayers = {}
		
		for i=#Players, 1, -1 do
		
			table.insert(ReversedPlayers, Players[i])
		
		end
		
		Players = ReversedPlayers
	
	else
		CardFunctions.SKIP()
	end
	

end

function CardFunctions.DRAW_TWO()

	DrawXCards(2)

end

function CardFunctions.DRAW_FOUR(Card)

	DrawXCards(4)
	WildCardColorSelection(Card)

end

function CardFunctions.WILD(Card)
	WildCardColorSelection(Card)
end

function SpecialCardCheck(Card)

	local CardValue = Card[1]
	
	for key, func in pairs(CardFunctions) do
	
		if func == CardFunctions[CardValue] then
			CardFunctions[CardValue](Card)
		end
		
	end

end

function Start()

	Deck = {}
	Pile = {}
	Players = {}

	for i, col in pairs(Color) do

		if col ~= Color.WILD then 

			NewNumberCard(0, col)

			for i = 0, 1 do

				for i=1,9 do
					NewNumberCard(i, col)
				end
			
				for i, sc in pairs(SpecialCardsColored) do
				
					NewNumberCard(sc, col)
				
				end
			
			end
		
		else
			
			for i = 0, 3 do

				for i, sc in pairs(SpecialCardsNonColored) do
				
					NewNumberCard(sc, col)
				
				end
			
			end
			
		end

	end
	
	-- for i, card in pairs(Deck) do
	
		-- PrintCard(card)
	
	-- end

	ShuffleDeck()

	print("Welcome to single player Uno!")
	print("Enter how many Bots there are.")
	PlayerCount = io.read("*n") + 1
	
	for i=1, PlayerCount do
	
		local Hand = {}
		
		for i=1, StartingHandSize do
		
			TakeFromDeck(Hand)
		
		end
		
		local ply = {i, Hand}
	
		table.insert(Players, ply)
	
	end
	
	TakeFromDeck(Pile)
	while Pile[#Pile][2] == Color.WILD do
		TakeFromDeck(Pile)
	end
	CurrentTurn = 1
	GameLoop()
	
end

function GetValidCard(ply, vctbl) --also fixes wild cards cause idk why they keep getting colored

	local Hand = ply[2]

	for i, Card in pairs(Hand) do
	
		local CardValue = Card[1]

		if CardValue == "WILD" or CardValue == "DRAW_FOUR" then
			Card[2] = Color.WILD
		end

	end

	for i, Card in pairs(Hand) do
	
		if CanCardBePlayed(Card) then
		
			table.insert(vctbl, Card)
		
		end
	
	end

end

function Turn(ply)

	::StartOfTurn::
	
	print("Cards in Deck: "..#Deck)
	print("Cards in Pile: "..#Pile)
	print("")
	print("Top Card on Pile: ")
	PrintCard(Pile[#Pile])
	print("")
	print("Handsizes:")
	for i, playa in ipairs(Players) do
	
		print(playa[1]..": "..#playa[2])
	
	end

	local PlayerNumber = ply[1]
	local Hand = ply[2]
	
	local ValidCards = {}

	while #ValidCards <= 0 do
	
		GetValidCard(ply, ValidCards)
	
		if #ValidCards <= 0 then
			
			print("Drawing Card")
			TakeFromDeck(Hand)
			
		end
	
	end

	print('Player '..PlayerNumber..'\'s turn!')
	print("")
	
	local PlayedCard
	
	if PlayerNumber == 1 then --if not bot
	
		print('Hand:')
		for i, Card in pairs(Hand) do
			PrintCard(Card)
		end
		print("")
		

		print("")
		print("Valid Cards:")
		for i, Card in ipairs(ValidCards) do
		
			if i == SelectedCard then
				os.execute('echo | set /p=[7m')
			end
		
			PrintCard(Card)
			os.execute('echo | set /p=[0m')
		end
	
		print("")
		print("Press P then Enter to select the highlighted card.")
		print("Press 1, to move selection up, or 2 to move it down, then press Enter to change the selection.")
		local MoveInput = io.read("*n")
		io.stdin:read'*l'
		
		if MoveInput == 1 or MoveInput == 2 then
		
			if MoveInput == 1 then
			
				SelectedCard = SelectedCard - 1
			
			else
			
				SelectedCard = SelectedCard + 1
			
			end

			if SelectedCard > #ValidCards then
				SelectedCard = 1
			elseif SelectedCard <= 0 then
				SelectedCard = #ValidCards
			end

			os.execute("cls")
			goto StartOfTurn		
			
		end
		
		PlayedCard = ValidCards[SelectedCard]

	else --bot
	
		local randomIndex = math.random(1, #ValidCards)
		PlayedCard = ValidCards[randomIndex]
	
	end
	
	SpecialCardCheck(PlayedCard)
	table.insert(Pile, PlayedCard)
	table.remove(Hand, SelectedCard)
	
	if #Hand <=0 then
		table.remove(Players, CurrentTurn)
	end

end

function GameLoop()

	os.execute("cls")
	
	while #Players > 1 do
		os.execute("cls")
		SelectedCard = 1
	
		if #Deck <= 0 then
			print("Shuffling Pile into Deck.")
			print("")
			PileToDeck()
		end


		if CurrentTurn > #Players then
		
			CurrentTurn = 1
		
		end

		Turn(Players[CurrentTurn])
		CurrentTurn = CurrentTurn + 1
		
	end
	
	local Loser = Players[1]
	local LoserNum = Loser[1]
	local Hand = Loser[2]

	print("Player "..LoserNum.." loses the game with "..#Hand.." cards in their hand!")
	print()
	print("Press enter to play again!")
	io.stdin:read'*l'
	Start()
	return
	
end

Start()