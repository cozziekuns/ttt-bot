require_relative 'board'
require_relative 'mcts'
require_relative 'minimax'

def check_result(board)
  result = board.result
  
  return nil if result.nil?
  
  case result
  when -1; puts "Opponent wins!"
  when 0; puts "Draw!"
  when 1; puts "Player wins!"
  end

  return result
end

def play
  result = nil
  
  board = Board.new
  turn = rand(2) * 2 - 1

  loop do
    puts board
    result = check_result(board)

    break if result

    case turn
    when -1
      t = Time.now
      
      move, score = minimax(board, -1)
      
      # Evaluation is normalized to [0, 1]
      evaluation = (score + 1) * 0.5
      
      t = Time.now - t
      
      puts "Minimax's Turn: (#{move[0]}, #{move[1]}). Eval: #{evaluation}. Time: #{t}"
    when 1
      t = Time.now
      
      move, evaluation = mcts(board, 1)

      t = Time.now - t
      
      puts "MCTS's Turn: (#{move[0]}, #{move[1]}). Eval: #{evaluation}. Time: #{t}"
    end
    
    board.place(*move, turn)
    turn = -turn
  end

  return result
end

score = 0

w = 0
l = 0
d = 0

100.times { 
  res = play

  case res
  when -1; l += 1
  when 0; d += 1
  when 1; w += 1
  end

  score += res
}

puts "Final score: #{score}! W: #{w}, L: #{l}, D: #{d}"

=begin
# Player Move:
    move = nil

    while move.nil?
      move = gets.split(",").map { |s| s.strip.to_i }
      
      if board.at(*move) != 0
        puts "(#{move[0]}, #{move[1]}) is an invalid move!"

        move = nil
      end
    end
=end

