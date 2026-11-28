#=============================================================================
# ** Board
#=============================================================================

class Board

  PIECES = ["X", ".", "O"]

  attr_reader   :grid

  def initialize(grid = nil)
    @grid = grid.nil? ? Array.new(3) { Array.new(3, 0) } : grid
    
    @squares_filled = 
      @grid.map { |row| 
        row.map { |square| square.abs }.sum 
      }.sum
  end

  def at(x, y)
    @grid[y][x]
  end

  def place(x, y, color)
    @grid[y][x] = color

    @squares_filled += 1
  end

  def remove(x, y)
    @grid[y][x] = 0

    @squares_filled -= 1
  end

  def to_s
    @grid.map { |row| 
      row.map { |i| PIECES[i + 1] }.to_s
    }.join("\n")
  end

  def result
    # Game cannot finish until one player has placed at least 3
    # pieces (3 + 2 = 5)
    return nil if @squares_filled < 5

    # Check each row
    @grid.each { |row|
      return row[0] if row[0] != 0 and row.uniq.size == 1 
    }

    # Check each col
    0.upto(2) { |x|
      col = [@grid[0][x], @grid[1][x], @grid[2][x]]
      
      return col[0] if col[0] != 0 and col.uniq.size == 1
    }

    # Check both diagonals
    diag_a = [@grid[0][0], @grid[1][1], @grid[2][2]]
    diag_b = [@grid[0][2], @grid[1][1], @grid[2][0]]

    return diag_a[0] if diag_a[0] != 0 and diag_a.uniq.size == 1
    return diag_b[0] if diag_b[0] != 0 and diag_b.uniq.size == 1

    # Game is a tie if all 9 squares are filled.
    return 0 if @squares_filled == 9
    
    # Game is not over.
    return nil
  end
end

def get_candidate_moves(board)
  moves = []

  3.times { |y|
    3.times { |x|
      moves.push([x, y]) if board.at(x, y) == 0
    }
  }

  return moves
end

def copy_2d_grid(grid)
  new_grid_instance = Array.new(grid.size) { Array.new(grid[0].size) }
  
  grid.size.times { |y|
    grid[y].size.times { |x| 
      new_grid_instance[y][x] = grid[y][x]
    }
  }

  return new_grid_instance
end

