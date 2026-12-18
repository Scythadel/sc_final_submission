module input_module
  implicit none
  use constants
  integer, parameter :: name_length = 16
contains

    subroutine fail(msg)
        character(len=*), intent(in) :: msg
        print *, 'Error: ', trim(msg)
        stop 1
    end subroutine fail

    subroutine read_input(filename, names, mass, pos, vel, dt, nsteps)
        character(len=*), intent(in) :: filename
        character(len=name_length), allocatable, intent(out) :: names(:)
        real(dp), allocatable, intent(out) :: mass(:), pos(:,:), vel(:,:)
        real(dp), intent(out) :: dt
        integer, intent(out) :: nsteps
        character(len=256) :: line, key, value
        real(dp) :: t_total
    end subroutine read_input