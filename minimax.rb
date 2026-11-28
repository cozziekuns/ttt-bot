require_relative 'board'

def minimax(board, turn = -1, depth = 0)
  result = board.result

  return [nil, result] if !result.nil?

  moves = get_candidate_moves(board)

  best_move = nil
  best_score = nil

  moves.each { |move|
    # Since we know we can explore the whole tree, this 
    # is basically DFS with backtracking.
    board.place(*move, turn)

    _, score = minimax(board, -turn, depth + 1)

    board.remove(*move)

    if best_score.nil? or turn * score > turn * best_score
      best_move = move
      best_score = score
    end

    # Maximal score is a win for the current turn player
    break if score == turn
  } 

  # Evaulation must be normalized to [0, 1].
  evaluation = (best_score + 1) * 0.5
  
  return [best_move, evaluation]
end
