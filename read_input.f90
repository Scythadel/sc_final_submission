module input_module
  implicit none
  use constants
  integer, parameter :: name_length = 16
contains

    subroutine error_message(msg)
        character(len=*), intent(in) :: msg
        print *, 'Error: ', trim(msg)
        stop 1
    end subroutine error_message