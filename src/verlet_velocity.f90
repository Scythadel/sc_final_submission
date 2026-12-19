module verlet_velocity
  use constants
  use forces
  implicit none
contains

  subroutine verlet(mass, pos, vel, acc, dt)
    real(dp), intent(in) :: mass(:), dt
    real(dp), intent(inout) :: pos(:,:), vel(:,:), acc(:,:)
    real(dp) :: acc_new(3, size(mass))

    pos = pos + vel * dt + 0.5_dp * acc * dt**2
    call acceleration(mass, pos, acc_new)
    vel = vel + 0.5_dp * (acc + acc_new) * dt
    acc = acc_new
  end subroutine verlet
end module verlet_velocity