module verlet_velocity
  use constants
  use forces
  implicit none
contains

  subroutine verlet(mass, pos, vel, acc, dt)
    real(dp), intent(in) :: mass(:), dt